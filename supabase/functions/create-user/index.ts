import { createClient } from 'npm:@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, Authorization, X-Client-Info, Apikey',
};

interface CreateUserRequest {
  email: string;
  password: string;
  full_name: string;
  created_by: string;
}

Deno.serve(async (req: Request) => {
  if (req.method === 'OPTIONS') {
    return new Response(null, {
      status: 200,
      headers: corsHeaders,
    });
  }

  try {
    console.log('Starting create-user function');
    
    const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
    const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
    const supabase = createClient(supabaseUrl, supabaseServiceKey, {
      auth: {
        autoRefreshToken: false,
        persistSession: false,
      },
    });

    const authHeader = req.headers.get('Authorization');
    if (!authHeader) {
      throw new Error('Non authentifie');
    }

    const token = authHeader.replace('Bearer ', '');
    const { data: { user }, error: authError } = await supabase.auth.getUser(token);
    
    if (authError || !user) {
      console.error('Auth error:', authError);
      throw new Error('Non authentifie');
    }

    console.log('User authenticated:', user.id);

    const { data: profile, error: profileError } = await supabase
      .from('profiles')
      .select('role')
      .eq('id', user.id)
      .maybeSingle();

    if (profileError) {
      console.error('Profile error:', profileError);
      throw new Error('Erreur profil: ' + profileError.message);
    }

    if (!profile) {
      throw new Error('Profil non trouve');
    }

    console.log('User role:', profile.role);

    if (profile.role !== 'admin' && profile.role !== 'super_admin') {
      throw new Error('Permission refusee');
    }

    const { count } = await supabase
      .from('profiles')
      .select('id', { count: 'exact', head: true })
      .in('role', ['admin', 'super_admin'])
      .eq('is_active', true);

    if (count && count >= 2) {
      throw new Error('Limite de 2 administrateurs atteinte');
    }

    const body: CreateUserRequest = await req.json();

    if (!body.email || !body.password || !body.full_name) {
      throw new Error('Donnees manquantes');
    }

    console.log('Creating user:', body.email);

    const { data: newUser, error: createError } = await supabase.auth.admin.createUser({
      email: body.email,
      password: body.password,
      email_confirm: true,
      user_metadata: {
        full_name: body.full_name,
      },
    });

    if (createError) {
      console.error('Create user error:', createError);
      throw new Error('Erreur creation auth: ' + createError.message);
    }

    if (!newUser.user) {
      throw new Error('Utilisateur non cree');
    }

    console.log('User created in auth:', newUser.user.id);

    await new Promise(resolve => setTimeout(resolve, 2000));

    console.log('Checking if profile exists');
    const { data: existingProfile } = await supabase
      .from('profiles')
      .select('id')
      .eq('id', newUser.user.id)
      .maybeSingle();

    if (!existingProfile) {
      console.error('Profile not created by trigger, cleaning up');
      await supabase.auth.admin.deleteUser(newUser.user.id);
      throw new Error('Le profil n a pas ete cree automatiquement. Verifiez les triggers.');
    }

    console.log('Updating profile');
    const { error: profileUpdateError } = await supabase
      .from('profiles')
      .update({
        full_name: body.full_name,
        role: 'gestionnaire',
        is_active: true,
        created_by: body.created_by,
      })
      .eq('id', newUser.user.id);

    if (profileUpdateError) {
      console.error('Profile update error:', profileUpdateError);
      await supabase.auth.admin.deleteUser(newUser.user.id);
      throw new Error('Erreur mise a jour profil: ' + profileUpdateError.message);
    }

    console.log('Creating audit log');
    const { error: auditError } = await supabase.from('audit_logs').insert({
      user_id: user.id,
      action: 'create_user',
      table_name: 'profiles',
      record_id: newUser.user.id,
      details: {
        email: body.email,
        full_name: body.full_name,
      },
    });

    if (auditError) {
      console.error('Audit log error (non-critical):', auditError);
    }

    console.log('User creation successful');
    return new Response(
      JSON.stringify({
        success: true,
        user: {
          id: newUser.user.id,
          email: newUser.user.email,
        },
      }),
      {
        status: 200,
        headers: {
          ...corsHeaders,
          'Content-Type': 'application/json',
        },
      }
    );
  } catch (error: any) {
    console.error('Error in create-user function:', error);
    return new Response(
      JSON.stringify({
        error: error.message || 'Erreur lors de la creation',
      }),
      {
        status: 400,
        headers: {
          ...corsHeaders,
          'Content-Type': 'application/json',
        },
      }
    );
  }
});
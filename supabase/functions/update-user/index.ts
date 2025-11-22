import { createClient } from 'npm:@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, Authorization, X-Client-Info, Apikey',
};

interface UpdateUserRequest {
  user_id: string;
  full_name?: string;
  email?: string;
  password?: string;
}

Deno.serve(async (req: Request) => {
  if (req.method === 'OPTIONS') {
    return new Response(null, {
      status: 200,
      headers: corsHeaders,
    });
  }

  try {
    console.log('Starting update-user function');
    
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

    const body: UpdateUserRequest = await req.json();

    if (!body.user_id) {
      throw new Error('user_id requis');
    }

    console.log('Updating user:', body.user_id);

    // Vérifier que l'utilisateur à modifier existe et est un gestionnaire
    const { data: targetUser, error: targetError } = await supabase
      .from('profiles')
      .select('role')
      .eq('id', body.user_id)
      .maybeSingle();

    if (targetError || !targetUser) {
      throw new Error('Utilisateur cible non trouve');
    }

    if (targetUser.role !== 'gestionnaire') {
      throw new Error('Seuls les gestionnaires peuvent etre modifies');
    }

    // Mettre à jour l'email et/ou le mot de passe dans auth.users si nécessaire
    const authUpdates: any = {};
    if (body.email) {
      authUpdates.email = body.email;
    }
    if (body.password) {
      authUpdates.password = body.password;
    }

    if (Object.keys(authUpdates).length > 0) {
      console.log('Updating auth user');
      const { error: authUpdateError } = await supabase.auth.admin.updateUserById(
        body.user_id,
        authUpdates
      );

      if (authUpdateError) {
        console.error('Auth update error:', authUpdateError);
        throw new Error('Erreur mise a jour auth: ' + authUpdateError.message);
      }
    }

    // Mettre à jour le profil
    const profileUpdates: any = {};
    if (body.full_name) {
      profileUpdates.full_name = body.full_name;
    }
    if (body.email) {
      profileUpdates.email = body.email;
    }

    if (Object.keys(profileUpdates).length > 0) {
      console.log('Updating profile');
      const { error: profileUpdateError } = await supabase
        .from('profiles')
        .update(profileUpdates)
        .eq('id', body.user_id);

      if (profileUpdateError) {
        console.error('Profile update error:', profileUpdateError);
        throw new Error('Erreur mise a jour profil: ' + profileUpdateError.message);
      }
    }

    console.log('Creating audit log');
    const { error: auditError } = await supabase.from('audit_logs').insert({
      user_id: user.id,
      action: 'update_user',
      table_name: 'profiles',
      record_id: body.user_id,
      details: {
        full_name: body.full_name,
        email: body.email,
        password_changed: !!body.password,
      },
    });

    if (auditError) {
      console.error('Audit log error (non-critical):', auditError);
    }

    console.log('User update successful');
    return new Response(
      JSON.stringify({
        success: true,
        message: 'Utilisateur modifie avec succes',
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
    console.error('Error in update-user function:', error);
    return new Response(
      JSON.stringify({
        error: error.message || 'Erreur lors de la modification',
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
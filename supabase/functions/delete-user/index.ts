import { createClient } from 'npm:@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, Authorization, X-Client-Info, Apikey',
};

interface DeleteUserRequest {
  user_id: string;
}

Deno.serve(async (req: Request) => {
  if (req.method === 'OPTIONS') {
    return new Response(null, {
      status: 200,
      headers: corsHeaders,
    });
  }

  try {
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
      throw new Error('Non authentifié');
    }

    const token = authHeader.replace('Bearer ', '');
    const { data: { user }, error: authError } = await supabase.auth.getUser(token);

    if (authError || !user) {
      throw new Error('Non authentifié');
    }

    const body: DeleteUserRequest = await req.json();

    if (!body.user_id) {
      throw new Error('user_id requis');
    }

    const { data: result, error: deleteError } = await supabase.rpc(
      'delete_user_account',
      { user_id_to_delete: body.user_id }
    );

    if (deleteError) {
      console.error('Delete error:', deleteError);
      throw new Error(deleteError.message || 'Erreur lors de la suppression');
    }

    if (result && !result.success) {
      throw new Error(result.error || 'Erreur lors de la suppression');
    }

    return new Response(
      JSON.stringify({
        success: true,
        message: result?.message || 'Utilisateur supprimé avec succès',
        deleted_user_id: result?.deleted_user_id,
        deleted_user_email: result?.deleted_user_email,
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
    console.error('Error in delete-user function:', error);
    return new Response(
      JSON.stringify({
        error: error.message || 'Erreur lors de la suppression',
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

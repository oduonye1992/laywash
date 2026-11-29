import { supabase } from './supabase';

export async function fetchLocationApi(url: string, options?: RequestInit) {
  const { data: { session } } = await supabase.auth.getSession();
  const headers = new Headers(options?.headers);

  if (session) {
    headers.set('Authorization', `Bearer ${session.access_token}`);
  }

  return fetch(url, { ...options, headers });
}

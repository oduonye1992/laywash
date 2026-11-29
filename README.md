# Laywash

Laywash is a Next.js dashboard for managing car wash operations, with Supabase for authentication and data.

## Run locally

You’ll need Node.js 20 or newer, npm, GNU Make, and a development Supabase project.

1. Install dependencies and create your local environment file.

   ```sh
   make install
   cp .env.example .env.local
   ```

2. In your Supabase project, find the **Project URL**, **anon key**, and **service-role key**. Set `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_ANON_KEY`, and `SUPABASE_SERVICE_ROLE_KEY` in `.env.local`. Keep the service-role key server-side. The notification settings are optional unless you use SMS or email.

3. Start the development server.

   ```sh
   make dev
   ```

Open [http://localhost:3000](http://localhost:3000). Sign-in and dashboard features require a Supabase database with the Laywash schema and a Supabase Auth account with a matching row in `public.users`.

## Run a production build locally

With `.env.local` configured, run:

```sh
make build
make start
```

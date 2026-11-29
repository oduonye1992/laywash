# Laywash

Laywash is a Next.js dashboard for managing car wash operations, with Supabase for authentication and data.

## Run locally

You’ll need Node.js 20 or newer, npm, GNU Make, and a development Supabase project.

1. Create your local environment file.

   ```sh
   cp .env.example .env.local
   ```

   Set `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_ANON_KEY`, and `SUPABASE_SERVICE_ROLE_KEY` using your development project’s URL and API keys. Keep the service-role key server-side. The notification settings are optional unless you use SMS or email.

2. For a fresh development database, sign in to the Supabase CLI and run setup with your project reference.

   ```sh
   npx --yes supabase@3.4.0 login
   make setup PROJECT_REF=your-development-project-ref
   ```

   Setup installs npm dependencies, applies the SQL migrations, and seeds two demo services. If your database is already set up, use `make install` to install dependencies.

3. Start the development server.

   ```sh
   make dev
   ```

Open [http://localhost:3000](http://localhost:3000). Sign-in requires a Supabase Auth account with a matching row in `public.users`.

## Run a production build locally

With `.env.local` configured, run:

```sh
make build
make start
```

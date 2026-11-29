# Laywash

Laywash is a Next.js dashboard for managing car wash operations, with Supabase for authentication and data.

## Run locally

You’ll need Node.js 20 or newer, npm, GNU Make, and a development Supabase project.

1. Create your local environment file.

   ```sh
   cp .env.example .env.local
   ```

   Set `PROJECT_REF`, `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_ANON_KEY`, and `SUPABASE_SERVICE_ROLE_KEY` for the same development Supabase project. The project reference is the 20-character subdomain in the project URL. Keep the service-role key server-side. The notification settings are optional unless you use SMS or email.

2. For a fresh development database, open **Connect → Session pooler** in the Supabase dashboard. Copy the IPv4 connection string on port `5432` to `SUPABASE_POOLER_URL` in `.env.local` and fill in the PostgreSQL database password. URL-encode any special characters in the password. Then run setup.

   ```sh
   make setup
   ```

   Setup installs npm dependencies and applies the SQL migrations through the pooler. The remote migration and dump targets also use this connection. If your database is already set up, use `make install` to install dependencies.

3. Start the development server.

   ```sh
   make dev
   ```

Open [http://localhost:3000](http://localhost:3000). Sign-in requires a Supabase Auth account with a matching row in `public.users`. Super admins can add services under **Operations → Services → Add Service**.

## Run a production build locally

With `.env.local` configured, run:

```sh
make build
make start
```

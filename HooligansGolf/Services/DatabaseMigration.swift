import Foundation

struct DatabaseMigration {
    
    // MARK: - Tablas principales
    
    static let createTablesSQL = """
    -- Tabla de usuarios (extiende la tabla auth.users predefinida)
    create table if not exists public.users (
        id uuid references auth.users on delete cascade primary key,
        email text not null unique,
        name text not null,
        handicap double precision default 0.0,
        location text default '',
        profile_image_url text,
        gender text,
        tournaments_played integer default 0,
        quick_matches_played integer default 0,
        achievements jsonb default '{}'::jsonb,
        privacy_settings jsonb default '{
            "profile_visibility": "public",
            "show_handicap": true,
            "show_location": true,
            "show_stats": true
        }'::jsonb,
        created_at timestamp with time zone default now(),
        updated_at timestamp with time zone default now()
    );
    
    -- Tabla de campos de golf
    create table if not exists public.golf_courses (
        id uuid primary key default gen_random_uuid(),
        name text not null,
        location text not null,
        description text,
        holes integer not null,
        par integer not null,
        length integer,
        rating double precision,
        slope integer,
        image_url text,
        created_at timestamp with time zone default now(),
        updated_at timestamp with time zone default now()
    );
    
    -- Tabla de torneos
    create table if not exists public.tournaments (
        id uuid primary key default gen_random_uuid(),
        name text not null,
        description text,
        start_date timestamp with time zone not null,
        end_date timestamp with time zone not null,
        course_id uuid references public.golf_courses(id) on delete cascade,
        creator_id uuid references public.users(id) on delete cascade,
        status text not null default 'pending',
        max_participants integer,
        registration_deadline timestamp with time zone,
        created_at timestamp with time zone default now(),
        updated_at timestamp with time zone default now()
    );
    
    -- Tabla de participantes de torneos
    create table if not exists public.tournament_participants (
        id uuid primary key default gen_random_uuid(),
        tournament_id uuid references public.tournaments(id) on delete cascade,
        user_id uuid references public.users(id) on delete cascade,
        status text not null default 'registered',
        handicap double precision,
        created_at timestamp with time zone default now(),
        updated_at timestamp with time zone default now(),
        unique(tournament_id, user_id)
    );
    
    -- Tabla de partidos rápidos
    create table if not exists public.quick_matches (
        id uuid primary key default gen_random_uuid(),
        course_id uuid references public.golf_courses(id) on delete cascade,
        creator_id uuid references public.users(id) on delete cascade,
        date timestamp with time zone not null,
        format text not null,
        status text not null default 'pending',
        created_at timestamp with time zone default now(),
        updated_at timestamp with time zone default now()
    );
    
    -- Tabla de jugadores de partidos rápidos
    create table if not exists public.quick_match_players (
        id uuid primary key default gen_random_uuid(),
        match_id uuid references public.quick_matches(id) on delete cascade,
        user_id uuid references public.users(id) on delete cascade,
        name text not null,
        handicap double precision default 0.0,
        gender text default 'male',
        tee_color text default 'blancas',
        scores integer[] default '{}',
        total_score integer default 0,
        stableford_points integer[] default '{}',
        net_scores integer[] default '{}',
        total_stableford integer default 0,
        total_net integer default 0,
        created_at timestamp with time zone default now(),
        updated_at timestamp with time zone default now(),
        unique(match_id, user_id)
    );
    """
    
    // MARK: - Triggers y funciones
    
    static let createTriggersSQL = """
    -- Función para actualizar updated_at
    create or replace function public.handle_updated_at()
    returns trigger as $$
    begin
        new.updated_at = now();
        return new;
    end;
    $$ language plpgsql;

    -- Trigger para actualizar updated_at en todas las tablas
    create trigger set_updated_at
        before update on public.users
        for each row
        execute procedure public.handle_updated_at();

    create trigger set_updated_at
        before update on public.golf_courses
        for each row
        execute procedure public.handle_updated_at();

    create trigger set_updated_at
        before update on public.tournaments
        for each row
        execute procedure public.handle_updated_at();

    create trigger set_updated_at
        before update on public.tournament_participants
        for each row
        execute procedure public.handle_updated_at();

    create trigger set_updated_at
        before update on public.quick_matches
        for each row
        execute procedure public.handle_updated_at();

    create trigger set_updated_at
        before update on public.quick_match_players
        for each row
        execute procedure public.handle_updated_at();
    """
    
    // MARK: - Políticas de seguridad (RLS)
    
    static let createSecurityPoliciesSQL = """
    -- Habilitar RLS en todas las tablas
    alter table public.users enable row level security;
    alter table public.golf_courses enable row level security;
    alter table public.tournaments enable row level security;
    alter table public.tournament_participants enable row level security;
    alter table public.quick_matches enable row level security;
    alter table public.quick_match_players enable row level security;

    -- Políticas para usuarios
    create policy "Los usuarios pueden ver todos los perfiles"
        on public.users for select
        using (true);

    create policy "Los usuarios pueden actualizar su propio perfil"
        on public.users for update
        using (auth.uid() = id);

    -- Políticas para campos de golf
    create policy "Cualquiera puede ver los campos de golf"
        on public.golf_courses for select
        using (true);

    create policy "Solo administradores pueden modificar campos de golf"
        on public.golf_courses for all
        using (auth.jwt() ->> 'role' = 'admin');

    -- Políticas para torneos
    create policy "Cualquiera puede ver los torneos"
        on public.tournaments for select
        using (true);

    create policy "Los usuarios pueden crear torneos"
        on public.tournaments for insert
        with check (auth.uid() = creator_id);

    create policy "Los creadores pueden actualizar sus torneos"
        on public.tournaments for update
        using (auth.uid() = creator_id);

    -- Políticas para participantes de torneos
    create policy "Cualquiera puede ver los participantes"
        on public.tournament_participants for select
        using (true);

    create policy "Los usuarios pueden registrarse en torneos"
        on public.tournament_participants for insert
        with check (auth.uid() = user_id);

    -- Políticas para partidos rápidos
    create policy "Anyone can view quick matches"
        on public.quick_matches for select
        using (true);

    create policy "Users can create quick matches"
        on public.quick_matches for insert
        with check (auth.uid() = creator_id);

    create policy "Quick match creators can update matches"
        on public.quick_matches for update
        using (auth.uid() = creator_id);

    create policy "Quick match creators can delete matches"
        on public.quick_matches for delete
        using (auth.uid() = creator_id);

    -- Políticas para jugadores de partidos rápidos
    create policy "Anyone can view players"
        on public.quick_match_players for select
        using (true);

    create policy "Users can join matches"
        on public.quick_match_players for insert
        with check (auth.uid() = user_id);

    create policy "Creator can add players"
        on public.quick_match_players for insert
        with check (
            EXISTS (
                SELECT 1 FROM quick_matches
                WHERE id = quick_match_players.quick_match_id
                AND creator_id = auth.uid()
            )
        );
    """
} 
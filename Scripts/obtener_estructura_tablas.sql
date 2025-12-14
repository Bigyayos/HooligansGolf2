-- Consulta para obtener la estructura detallada de todas las tablas
-- Ejecutar en Supabase SQL Editor

SELECT 
    t.table_name,
    c.column_name,
    c.data_type,
    c.character_maximum_length,
    c.is_nullable,
    c.column_default,
    c.ordinal_position,
    CASE 
        WHEN pk.column_name IS NOT NULL THEN 'PRIMARY KEY'
        WHEN fk.column_name IS NOT NULL THEN 'FOREIGN KEY'
        ELSE ''
    END as key_type,
    CASE 
        WHEN fk.column_name IS NOT NULL THEN 
            (SELECT ccu.table_name 
             FROM information_schema.constraint_column_usage ccu
             WHERE ccu.constraint_name = fk_constraints.constraint_name)
        ELSE ''
    END as foreign_table
FROM information_schema.tables t
JOIN information_schema.columns c ON t.table_name = c.table_name
LEFT JOIN (
    SELECT ku.table_name, ku.column_name
    FROM information_schema.table_constraints tc
    JOIN information_schema.key_column_usage ku 
        ON tc.constraint_name = ku.constraint_name
    WHERE tc.constraint_type = 'PRIMARY KEY'
) pk ON t.table_name = pk.table_name AND c.column_name = pk.column_name
LEFT JOIN (
    SELECT ku.table_name, ku.column_name, tc.constraint_name
    FROM information_schema.table_constraints tc
    JOIN information_schema.key_column_usage ku 
        ON tc.constraint_name = ku.constraint_name
    WHERE tc.constraint_type = 'FOREIGN KEY'
) fk_constraints ON t.table_name = fk_constraints.table_name AND c.column_name = fk_constraints.column_name
LEFT JOIN (
    SELECT ku.table_name, ku.column_name
    FROM information_schema.table_constraints tc
    JOIN information_schema.key_column_usage ku 
        ON tc.constraint_name = ku.constraint_name
    WHERE tc.constraint_type = 'FOREIGN KEY'
) fk ON t.table_name = fk.table_name AND c.column_name = fk.column_name
WHERE t.table_schema = 'public' 
    AND t.table_type = 'BASE TABLE'
    AND t.table_name IN (
        'users',
        'quick_matches',
        'quick_match_players',
        'individual_matches',
        'individual_match_players',
        'fourball_matches',
        'fourball_match_players',
        'foursome_matches',
        'foursome_match_players',
        'foursome_match_pairs',
        'greensome_matches',
        'greensome_match_players',
        'greensome_match_pairs',
        'scramble_matches',
        'scramble_match_players',
        'scramble_match_pairs',
        'tournaments',
        'tournament_participants',
        'tournament_groups',
        'golf_courses',
        'golf_course_holes',
        'golf_course_tees',
        'tee_distances'
    )
ORDER BY t.table_name, c.ordinal_position; 
-- SEO Semantic Analyzer - Supabase Database Setup
-- Ejecuta este script en el SQL Editor de tu proyecto Supabase

-- =====================================================================
-- HABILITAR EXTENSIONES NECESARIAS
-- =====================================================================

-- Habilitar la extensión vector para embeddings
CREATE EXTENSION IF NOT EXISTS vector;

-- Habilitar extensión para UUID
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =====================================================================
-- TABLA PRINCIPAL: PÁGINAS CRAWLEADAS
-- =====================================================================

-- Tabla para almacenar el contenido crawleado y chunkeado
CREATE TABLE IF NOT EXISTS crawled_pages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    url TEXT NOT NULL,
    chunk_number INTEGER NOT NULL,
    content TEXT NOT NULL,
    metadata JSONB,
    embedding vector(1536),
    source_id TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    -- Campos específicos para SEO
    page_title TEXT,
    page_lang TEXT,
    word_count INTEGER,
    char_count INTEGER,
    headers JSONB, -- Estructura de headers de la página
    
    UNIQUE(url, chunk_number)
);

-- =====================================================================
-- TABLA: EJEMPLOS DE CÓDIGO (para USE_AGENTIC_RAG)
-- =====================================================================

-- Tabla especializada para código y ejemplos técnicos
CREATE TABLE IF NOT EXISTS code_examples (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    url TEXT NOT NULL,
    chunk_number INTEGER NOT NULL,
    content TEXT NOT NULL,
    summary TEXT,
    metadata JSONB,
    embedding vector(1536),
    source_id TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    -- Campos específicos para código
    language TEXT,
    complexity_score FLOAT,
    
    UNIQUE(url, chunk_number)
);

-- =====================================================================
-- TABLA: FUENTES DE CONTENIDO
-- =====================================================================

-- Tabla para metadata de fuentes (dominios, sitios web)
CREATE TABLE IF NOT EXISTS sources (
    source_id TEXT PRIMARY KEY,
    summary TEXT,
    total_words INTEGER DEFAULT 0,
    total_pages INTEGER DEFAULT 0,
    crawl_status TEXT DEFAULT 'active',
    last_crawled TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    -- Campos específicos para análisis SEO
    domain_authority FLOAT,
    topic_clusters JSONB, -- Clusters temáticos identificados
    main_entities JSONB,  -- Entidades principales del dominio
    
    -- Metadata del sitio
    site_metadata JSONB -- robots.txt, sitemap info, etc.
);

-- =====================================================================
-- TABLA: ENTIDADES SEMÁNTICAS
-- =====================================================================

-- Tabla para almacenar entidades extraídas del contenido
CREATE TABLE IF NOT EXISTS semantic_entities (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    entity_type TEXT NOT NULL, -- PERSON, ORG, PRODUCT, TOPIC, etc.
    description TEXT,
    embedding vector(1536),
    confidence_score FLOAT DEFAULT 0.0,
    frequency INTEGER DEFAULT 1,
    
    -- Referencias de donde aparece
    sources JSONB, -- Array de source_ids donde aparece
    pages JSONB,   -- Array de URLs donde aparece
    
    -- Campos para SEO semántico  
    schema_type TEXT, -- Tipo de Schema.org sugerido
    canonical_url TEXT, -- URL canónica para esta entidad
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    UNIQUE(name, entity_type)
);

-- =====================================================================
-- TABLA: MENCIONES DE ENTIDADES
-- =====================================================================

-- Tabla de relación entre páginas y entidades
CREATE TABLE IF NOT EXISTS entity_mentions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    page_id UUID REFERENCES crawled_pages(id) ON DELETE CASCADE,
    entity_id UUID REFERENCES semantic_entities(id) ON DELETE CASCADE,
    
    -- Contexto de la mención
    mention_context TEXT,
    mention_count INTEGER DEFAULT 1,
    prominence_score FLOAT DEFAULT 0.0, -- Qué tan prominente es en la página
    
    -- Información de enlaces
    has_internal_link BOOLEAN DEFAULT FALSE,
    anchor_text TEXT,
    link_target TEXT,
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    UNIQUE(page_id, entity_id)
);

-- =====================================================================
-- TABLA: KEYWORDS Y TÉRMINOS SEO
-- =====================================================================

-- Tabla para keywords identificadas y su análisis
CREATE TABLE IF NOT EXISTS seo_keywords (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    keyword_phrase TEXT NOT NULL,
    search_volume INTEGER,
    difficulty_score FLOAT,
    intent_type TEXT, -- informational, transactional, navigational
    
    -- Análisis semántico
    related_entities JSONB, -- Entidades relacionadas
    embedding vector(1536),
    
    -- Métricas de rendimiento
    current_ranking INTEGER,
    target_ranking INTEGER,
    
    -- Referencias
    target_pages JSONB, -- URLs que apuntan a esta keyword
    competing_pages JSONB, -- URLs que compiten por esta keyword
    
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    UNIQUE(keyword_phrase)
);

-- =====================================================================
-- TABLA: ANÁLISIS DE COMPETIDORES
-- =====================================================================

-- Tabla para análisis competitivo
CREATE TABLE IF NOT EXISTS competitor_analysis (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    competitor_domain TEXT NOT NULL,
    our_domain TEXT NOT NULL,
    
    -- Análisis de gaps
    content_gaps JSONB,  -- Temas que ellos cubren y nosotros no
    entity_gaps JSONB,   -- Entidades que mencionan más
    keyword_gaps JSONB,  -- Keywords donde nos superan
    
    -- Métricas comparativas
    semantic_overlap FLOAT, -- Similitud semántica general
    authority_comparison JSONB, -- Comparación de autoridad temática
    
    analysis_date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    UNIQUE(competitor_domain, our_domain, analysis_date::DATE)
);

-- =====================================================================
-- ÍNDICES PARA OPTIMIZACIÓN
-- =====================================================================

-- Índices para búsquedas vectoriales
CREATE INDEX IF NOT EXISTS crawled_pages_embedding_idx 
ON crawled_pages USING ivfflat (embedding vector_cosine_ops) 
WITH (lists = 100);

CREATE INDEX IF NOT EXISTS code_examples_embedding_idx 
ON code_examples USING ivfflat (embedding vector_cosine_ops) 
WITH (lists = 100);

CREATE INDEX IF NOT EXISTS semantic_entities_embedding_idx 
ON semantic_entities USING ivfflat (embedding vector_cosine_ops) 
WITH (lists = 100);

-- Índices para búsquedas de texto
CREATE INDEX IF NOT EXISTS crawled_pages_content_gin_idx 
ON crawled_pages USING gin(to_tsvector('english', content));

CREATE INDEX IF NOT EXISTS crawled_pages_source_idx 
ON crawled_pages(source_id);

CREATE INDEX IF NOT EXISTS crawled_pages_url_idx 
ON crawled_pages(url);

-- Índices para entidades
CREATE INDEX IF NOT EXISTS entities_name_idx 
ON semantic_entities(name);

CREATE INDEX IF NOT EXISTS entities_type_idx 
ON semantic_entities(entity_type);

-- Índices para menciones
CREATE INDEX IF NOT EXISTS mentions_page_entity_idx 
ON entity_mentions(page_id, entity_id);

-- =====================================================================
-- FUNCIONES DE UTILIDAD
-- =====================================================================

-- Función para búsqueda híbrida (vector + texto)
CREATE OR REPLACE FUNCTION hybrid_search_pages(
    query_text TEXT,
    query_embedding VECTOR(1536),
    source_filter TEXT DEFAULT NULL,
    match_count INT DEFAULT 10
)
RETURNS TABLE (
    id UUID,
    url TEXT,
    content TEXT,
    metadata JSONB,
    source_id TEXT,
    similarity FLOAT,
    text_rank FLOAT
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    WITH vector_search AS (
        SELECT 
            p.id,
            p.url,
            p.content,
            p.metadata,
            p.source_id,
            1 - (p.embedding <=> query_embedding) AS similarity,
            0.0 AS text_rank
        FROM crawled_pages p
        WHERE (source_filter IS NULL OR p.source_id = source_filter)
        ORDER BY p.embedding <=> query_embedding
        LIMIT match_count
    ),
    text_search AS (
        SELECT 
            p.id,
            p.url,
            p.content,
            p.metadata,
            p.source_id,
            0.0 AS similarity,
            ts_rank(to_tsvector('english', p.content), plainto_tsquery('english', query_text)) AS text_rank
        FROM crawled_pages p
        WHERE (source_filter IS NULL OR p.source_id = source_filter)
            AND to_tsvector('english', p.content) @@ plainto_tsquery('english', query_text)
        ORDER BY ts_rank(to_tsvector('english', p.content), plainto_tsquery('english', query_text)) DESC
        LIMIT match_count
    )
    SELECT DISTINCT
        COALESCE(v.id, t.id) AS id,
        COALESCE(v.url, t.url) AS url,
        COALESCE(v.content, t.content) AS content,
        COALESCE(v.metadata, t.metadata) AS metadata,
        COALESCE(v.source_id, t.source_id) AS source_id,
        GREATEST(COALESCE(v.similarity, 0), COALESCE(t.text_rank, 0)) AS similarity,
        COALESCE(t.text_rank, 0) AS text_rank
    FROM vector_search v
    FULL OUTER JOIN text_search t ON v.id = t.id
    ORDER BY similarity DESC, text_rank DESC
    LIMIT match_count;
END;
$$;

-- =====================================================================
-- TRIGGERS PARA TIMESTAMPS AUTOMÁTICOS
-- =====================================================================

-- Función para actualizar updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Triggers para actualizar updated_at automáticamente
CREATE TRIGGER update_crawled_pages_updated_at BEFORE UPDATE ON crawled_pages FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_code_examples_updated_at BEFORE UPDATE ON code_examples FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_sources_updated_at BEFORE UPDATE ON sources FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_semantic_entities_updated_at BEFORE UPDATE ON semantic_entities FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_seo_keywords_updated_at BEFORE UPDATE ON seo_keywords FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =====================================================================
-- CONFIGURACIÓN INICIAL
-- =====================================================================

-- Insertar configuración inicial si no existe
INSERT INTO sources (source_id, summary, crawl_status)
VALUES ('_system', 'Sistema interno - configuración inicial', 'active')
ON CONFLICT (source_id) DO NOTHING;

-- =====================================================================
-- COMENTARIOS Y DOCUMENTACIÓN
-- =====================================================================

COMMENT ON TABLE crawled_pages IS 'Contenido web crawleado y chunkeado para análisis SEO semántico';
COMMENT ON TABLE code_examples IS 'Ejemplos de código extraídos del contenido técnico';
COMMENT ON TABLE sources IS 'Metadata de fuentes de contenido (dominios, sitios)';
COMMENT ON TABLE semantic_entities IS 'Entidades semánticas extraídas del contenido';
COMMENT ON TABLE entity_mentions IS 'Relaciones entre páginas y entidades mencionadas';
COMMENT ON TABLE seo_keywords IS 'Keywords y términos SEO identificados';
COMMENT ON TABLE competitor_analysis IS 'Análisis comparativo con competidores';

COMMENT ON FUNCTION hybrid_search_pages IS 'Búsqueda híbrida combinando similitud vectorial y relevancia textual';

-- =====================================================================
-- VERIFICACIÓN DE SETUP
-- =====================================================================

-- Verificar que todas las tablas se crearon correctamente
DO $$
DECLARE
    table_count INTEGER;
BEGIN
    SELECT COUNT(*) INTO table_count
    FROM information_schema.tables 
    WHERE table_schema = 'public' 
    AND table_name IN (
        'crawled_pages', 'code_examples', 'sources', 
        'semantic_entities', 'entity_mentions', 
        'seo_keywords', 'competitor_analysis'
    );
    
    IF table_count = 7 THEN
        RAISE NOTICE '✅ Setup completado correctamente. % tablas creadas.', table_count;
    ELSE
        RAISE NOTICE '⚠️  Setup incompleto. Solo % de 7 tablas creadas.', table_count;
    END IF;
END
$$;

-- Mostrar resumen de tablas creadas
SELECT 
    schemaname,
    tablename,
    tableowner
FROM pg_tables 
WHERE schemaname = 'public' 
AND tablename IN (
    'crawled_pages', 'code_examples', 'sources', 
    'semantic_entities', 'entity_mentions', 
    'seo_keywords', 'competitor_analysis'
)
ORDER BY tablename;

-- =====================================================================
-- FIN DEL SETUP
-- =====================================================================

-- ¡Setup completado! 
-- Ahora puedes usar tu SEO Semantic Analyzer con Supabase.
-- Recuerda configurar las variables de entorno SUPABASE_URL y SUPABASE_SERVICE_KEY
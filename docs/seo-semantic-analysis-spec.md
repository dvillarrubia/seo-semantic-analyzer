# Herramienta de Análisis de SEO Semántico - Especificación Completa

## URL del Repositorio Base
https://github.com/coleam00/mcp-crawl4ai-rag

## Objetivo del Proyecto

Adaptar el proyecto `mcp-crawl4ai-rag` para crear una potente herramienta de análisis de SEO semántico. Esta herramienta rastreará automáticamente los sitios web, construirá un grafo de conocimiento del contenido e identificará oportunidades accionables para mejorar el SEO semántico.

## Casos de Uso Detallados

### 1. Optimización de Enlaces Internos
**Descripción:** Identificar páginas que mencionan entidades importantes pero que no enlazan a la página canónica de esa entidad.

**Funcionalidades:**
- Detectar menciones de entidades sin enlaces internos
- Sugerir anchor text optimizado basado en el contexto
- Calcular PageRank interno y distribución de link juice
- Identificar páginas huérfanas sin enlaces internos

**Consultas Cypher:**
```cypher
// Páginas que mencionan una entidad pero no enlazan a su página canónica
MATCH (page:WebPage)-[:MENTIONS]->(entity:Entity)
WHERE NOT EXISTS((page)-[:LINKS_TO]->(:WebPage {canonical_entity: entity.name}))
RETURN page.url, entity.name, page.title
```

**Métricas de Éxito:**
- Incremento del 15% en enlaces internos optimizados
- Mejora del 20% en el PageRank interno promedio

### 2. Análisis de Brechas de Contenido
**Descripción:** Descubrir temas por los que los competidores están posicionando pero que no están cubiertos en nuestro sitio web.

**Funcionalidades:**
- Comparación semántica entre sitios web
- Identificación de entidades competitivas no cubiertas
- Análisis de densidad temática por clusters
- Recomendaciones de contenido basadas en gaps semánticos

**Consultas Cypher:**
```cypher
// Entidades populares en competidores que no están en nuestro sitio
MATCH (competitor:Website)-[:HAS_PAGE]->(comp_page:WebPage)-[:MENTIONS]->(entity:Entity)
WHERE competitor.domain <> 'mi-sitio.com'
WITH entity, COUNT(comp_page) as mentions_competitors
MATCH (my_site:Website {domain: 'mi-sitio.com'})-[:HAS_PAGE]->(my_page:WebPage)
WHERE NOT EXISTS((my_page)-[:MENTIONS]->(entity))
RETURN entity.name, entity.type, mentions_competitors
ORDER BY mentions_competitors DESC
```

**Métricas de Éxito:**
- Identificación de 50+ oportunidades de contenido mensualmente
- Cobertura temática incrementada en 25%

### 3. Recomendaciones de Datos Estructurados
**Descripción:** Encontrar oportunidades para añadir datos estructurados de Schema.org a las páginas para mejorar su apariencia en los resultados de búsqueda.

**Funcionalidades:**
- Detección automática de contenido estructurable
- Mapeo de entidades a tipos de Schema.org apropiados
- Validación de Schema existente
- Generación automática de JSON-LD

**Consultas Cypher:**
```cypher
// Páginas con entidades tipo 'Producto' sin Schema
MATCH (page:WebPage)-[:MENTIONS]->(entity:Entity {type: 'Producto'})
WHERE NOT EXISTS((page)-[:HAS_SCHEMA]->(:Schema {name: 'Product'}))
RETURN page.url, page.title, entity.name
```

**Métricas de Éxito:**
- 80% de páginas elegibles con Schema.org implementado
- Mejora del 30% en CTR desde resultados enriquecidos

### 4. Investigación y Expansión de Palabras Clave
**Descripción:** Encontrar nuevas palabras clave a las que dirigirse basándose en las relaciones semánticas entre entidades.

**Funcionalidades:**
- Expansión semántica de keywords basada en el grafo
- Análisis de co-ocurrencia de entidades
- Identificación de long-tail keywords
- Mapeo de intención de búsqueda por clusters semánticos

**Consultas Cypher:**
```cypher
// Entidades relacionadas para expansión de keywords
MATCH (seed:Entity {name: 'keyword-semilla'})-[:RELATED_TO*1..2]-(related:Entity)
MATCH (page:WebPage)-[:MENTIONS]->(related)
RETURN related.name, related.type, COUNT(page) as page_frequency
ORDER BY page_frequency DESC
```

**Métricas de Éxito:**
- Descubrimiento de 100+ nuevas oportunidades de keywords mensualmente
- Incremento del 40% en long-tail traffic

### 5. Análisis de Grupos de Temas (Topic Clusters)
**Descripción:** Analizar los grupos de temas existentes para identificar brechas y oportunidades de mejora.

**Funcionalidades:**
- Clustering automático basado en similitud semántica
- Identificación de pillar pages y supporting content
- Análisis de autoridad temática por cluster
- Detección de clusters débiles o incompletos

**Consultas Cypher:**
```cypher
// Análisis de densidad de clusters
MATCH (cluster:TopicCluster)<-[:PART_OF_CLUSTER]-(page:WebPage)
WITH cluster, COUNT(page) as page_count
MATCH (cluster)<-[:PART_OF_CLUSTER]-(page:WebPage)-[:MENTIONS]->(entity:Entity)
WITH cluster, page_count, COUNT(DISTINCT entity) as unique_entities
RETURN cluster.name, page_count, unique_entities, 
       (unique_entities * 1.0 / page_count) as semantic_density
ORDER BY semantic_density ASC
```

**Métricas de Éxito:**
- Mejora del 35% en la cohesión semántica de clusters
- Identificación de 20+ oportunidades de pillar content

### 6. Análisis de Competencia Semántica
**Descripción:** Comparar la cobertura semántica contra competidores para identificar ventajas y debilidades.

**Funcionalidades:**
- Benchmark semántico multi-sitio
- Análisis de overlap y gaps competitivos
- Identificación de nichos semánticos dominados por competidores
- Métricas de autoridad temática relativa

**Consultas Cypher:**
```cypher
// Análisis competitivo por entidad
MATCH (entity:Entity)<-[:MENTIONS]-(page:WebPage)<-[:HAS_PAGE]-(site:Website)
WITH entity, site.domain as domain, COUNT(page) as mentions
WITH entity, COLLECT({domain: domain, mentions: mentions}) as site_mentions
RETURN entity.name, site_mentions
ORDER BY SIZE([x IN site_mentions WHERE x.mentions > 5]) DESC
```

**Métricas de Éxito:**
- Identificación de 30+ oportunidades competitivas mensualmente
- Mejora del 25% en cobertura temática vs competidores

### 7. Detección de Canibalización de Keywords
**Descripción:** Identificar páginas que compiten por las mismas keywords/entidades, causando canibalización SEO.

**Funcionalidades:**
- Detección de páginas con overlap semántico alto
- Análisis de conflictos de intención de búsqueda
- Recomendaciones de consolidación o diferenciación
- Métricas de similitud semántica entre páginas

**Consultas Cypher:**
```cypher
// Páginas que compiten por las mismas entidades
MATCH (page1:WebPage)-[:MENTIONS]->(entity:Entity)<-[:MENTIONS]-(page2:WebPage)
WHERE page1 <> page2 AND page1.url CONTAINS page2.url[0..20]
WITH page1, page2, COUNT(entity) as shared_entities
WHERE shared_entities >= 3
RETURN page1.url, page2.url, shared_entities
ORDER BY shared_entities DESC
```

**Métricas de Éxito:**
- Reducción del 50% en casos de canibalización detectada
- Mejora del 20% en rankings por resolución de conflictos

### 8. Optimización de Anchor Text
**Descripción:** Analizar y optimizar el anchor text de enlaces internos para maximizar su valor SEO.

**Funcionalidades:**
- Análisis de distribución de anchor text
- Detección de sobre-optimización
- Sugerencias de variaciones semánticamente relacionadas
- Optimización contextual de anchor text

**Consultas Cypher:**
```cypher
// Análisis de anchor text por entidad target
MATCH (source:WebPage)-[link:LINKS_TO]->(target:WebPage)-[:MENTIONS]->(entity:Entity)
WHERE EXISTS(link.anchor_text)
WITH entity, COLLECT(link.anchor_text) as anchors
RETURN entity.name, anchors, SIZE(DISTINCT [a IN anchors | LOWER(a)]) as unique_anchors
ORDER BY SIZE(anchors) DESC
```

**Métricas de Éxito:**
- Diversificación del 40% en variaciones de anchor text
- Mejora del 15% en CTR de enlaces internos

### 9. Métricas de Autoridad Temática
**Descripción:** Calcular y monitorear métricas de autoridad temática basadas en el grafo de conocimiento.

**Funcionalidades:**
- Cálculo de Topic Authority Score por dominio semántico
- Análisis de profundidad vs amplitud temática
- Identificación de áreas de expertise y debilidades
- Benchmarking contra competidores

**Consultas Cypher:**
```cypher
// Cálculo de autoridad temática por cluster
MATCH (site:Website)-[:HAS_PAGE]->(page:WebPage)-[:PART_OF_CLUSTER]->(cluster:TopicCluster)
MATCH (page)-[:MENTIONS]->(entity:Entity)
WITH site, cluster, COUNT(DISTINCT page) as pages, COUNT(DISTINCT entity) as entities
WITH site, cluster, pages, entities, (pages * entities) as authority_score
RETURN site.domain, cluster.name, authority_score
ORDER BY authority_score DESC
```

**Métricas de Éxito:**
- Incremento del 30% en Topic Authority Score promedio
- Mejora del 25% en rankings para queries de nicho

## Ontología del Grafo de Conocimiento

### Etiquetas de Nodos

#### `WebPage`
Representa una única página en un sitio web.
- `url` (string, unique): La URL completa de la página
- `title` (string): El título de la página
- `html_content` (string): El contenido HTML completo
- `text_content` (string): El contenido de texto extraído
- `lang` (string): El idioma de la página
- `word_count` (integer): Número de palabras
- `crawled_at` (datetime): Timestamp del crawling
- `last_modified` (datetime): Última modificación detectada
- `canonical_entity` (string): Entidad principal de la página

#### `Website`
Representa un sitio web completo.
- `domain` (string, unique): El nombre de dominio
- `crawl_depth` (integer): Profundidad máxima de crawling
- `page_count` (integer): Número total de páginas
- `last_crawl` (datetime): Último crawling completo

#### `Entity`
Representa una entidad nombrada (persona, lugar, cosa o concepto).
- `name` (string, unique): El nombre de la entidad
- `type` (string): Tipo de entidad (Persona, Producto, Tema, etc.)
- `description` (string): Descripción breve
- `confidence` (float): Confianza en la extracción (0-1)
- `frequency` (integer): Frecuencia total de menciones
- `schema_type` (string): Tipo de Schema.org sugerido

#### `TopicCluster`
Representa un grupo de páginas semánticamente relacionadas.
- `name` (string, unique): Nombre del cluster
- `centroid_entities` (list): Entidades centrales del cluster
- `semantic_coherence` (float): Coherencia semántica (0-1)
- `page_count` (integer): Número de páginas en el cluster

#### `Schema`
Representa un tipo de Schema.org.
- `name` (string, unique): Nombre del esquema
- `required_properties` (list): Propiedades requeridas
- `recommended_properties` (list): Propiedades recomendadas

#### `Keyword`
Representa una palabra clave o frase de búsqueda.
- `phrase` (string, unique): La frase de la keyword
- `search_volume` (integer): Volumen de búsqueda mensual
- `difficulty` (float): Dificultad de ranking (0-1)
- `intent` (string): Intención de búsqueda (informacional, transaccional, etc.)

### Tipos de Relaciones

#### `HAS_PAGE`
Conecta un `Website` a una `WebPage`.
- `crawl_order` (integer): Orden de descubrimiento

#### `LINKS_TO`
Conecta una `WebPage` a otra `WebPage`.
- `anchor_text` (string): Texto del enlace
- `link_type` (string): interno/externo
- `nofollow` (boolean): Si tiene atributo nofollow

#### `MENTIONS`
Conecta una `WebPage` a una `Entity`.
- `mention_count` (integer): Número de menciones
- `prominence` (float): Prominencia en la página (0-1)
- `context` (string): Contexto de la mención

#### `PART_OF_CLUSTER`
Conecta una `WebPage` a un `TopicCluster`.
- `similarity_score` (float): Similitud semántica (0-1)

#### `HAS_SCHEMA`
Conecta una `WebPage` a un `Schema`.
- `implementation_status` (string): completo/parcial/faltante

#### `RELATED_TO`
Conecta dos `Entity`.
- `relationship_type` (string): Tipo de relación
- `strength` (float): Fuerza de la relación (0-1)

#### `TARGETS_KEYWORD`
Conecta una `WebPage` a un `Keyword`.
- `optimization_level` (string): nivel de optimización
- `current_ranking` (integer): Posición actual en SERP

## Arquitectura Técnica

### Stack Tecnológico
- **Python 3.9+**: Lenguaje principal
- **Docker**: Contenedorización
- **Neo4j**: Base de datos de grafos
- **Supabase**: Base de datos vectorial para embeddings
- **OpenAI API**: Generación de embeddings y análisis semántico
- **Crawl4AI**: Librería de web crawling
- **spaCy + transformers**: NLP y extracción de entidades
- **MCP**: Model Context Protocol
- **FastAPI**: API REST
- **Streamlit**: Dashboard web

### Componentes del Sistema

#### 1. Crawler Semántico (`semantic_crawler/`)
- `crawler.py`: Motor principal de crawling
- `entity_extractor.py`: Extracción de entidades con NLP
- `content_processor.py`: Procesamiento y limpieza de contenido
- `schema_detector.py`: Detección automática de Schema.org

#### 2. Motor de Grafos (`graph_engine/`)
- `neo4j_manager.py`: Gestión de conexiones Neo4j
- `graph_builder.py`: Construcción del grafo de conocimiento
- `query_engine.py`: Motor de consultas Cypher optimizadas
- `similarity_calculator.py`: Cálculo de similitudes semánticas

#### 3. Analizador SEO (`seo_analyzer/`)
- `opportunity_finder.py`: Identificación de oportunidades
- `competitor_analyzer.py`: Análisis competitivo
- `internal_linking.py`: Optimización de enlaces internos
- `content_gap_analyzer.py`: Análisis de brechas de contenido

#### 4. API y Dashboard (`web_interface/`)
- `api/`: FastAPI endpoints
- `dashboard/`: Streamlit dashboard
- `reports/`: Generación de reportes PDF/HTML

#### 5. Configuración (`config/`)
- `settings.py`: Configuración general
- `crawl_config.yaml`: Configuración de crawling
- `neo4j_schema.cypher`: Esquema de la base de datos

### Consideraciones de Escalabilidad

#### Para Sitios Grandes (>10k páginas)
- **Crawling Incremental**: Solo páginas modificadas
- **Priorización Inteligente**: Crawling basado en importancia
- **Procesamiento Paralelo**: Workers distribuidos
- **Caching Inteligente**: Cache de entidades y embeddings

#### Límites y Throttling
- Máximo 100 páginas/minuto por dominio
- Respeto automático de robots.txt
- Rate limiting adaptativos por respuesta del servidor
- Delay inteligente basado en carga del sitio

## Plan de Implementación

### Fase 1: Configuración Base (1-2 semanas)
- [ ] Clonar y adaptar repositorio base
- [ ] Configurar entorno Docker completo
- [ ] Establecer conexiones Neo4j y Supabase
- [ ] Implementar crawler básico con Crawl4AI

**Entregables:**
- Sistema base funcionando
- Crawler básico operativo
- Conexiones de BD establecidas

### Fase 2: Extracción de Entidades (2-3 semanas)
- [ ] Implementar pipeline de NLP con spaCy
- [ ] Integrar extracción de entidades
- [ ] Crear sistema de embeddings con OpenAI
- [ ] Desarrollar detector de Schema.org

**Entregables:**
- Extractor de entidades funcionando
- Pipeline de embeddings operativo
- Detección básica de Schema

### Fase 3: Construcción del Grafo (2-3 semanas)
- [ ] Implementar esquema completo en Neo4j
- [ ] Desarrollar builder del grafo de conocimiento
- [ ] Crear sistema de clustering semántico
- [ ] Implementar cálculo de relaciones entre entidades

**Entregables:**
- Grafo de conocimiento completo
- Sistema de clustering operativo
- Relaciones semánticas calculadas

### Fase 4: Motor de Análisis SEO (3-4 semanas)
- [ ] Implementar todos los casos de uso definidos
- [ ] Desarrollar motor de consultas optimizadas
- [ ] Crear sistema de recomendaciones
- [ ] Implementar análisis competitivo

**Entregables:**
- Motor de análisis completo
- Recomendaciones automáticas
- Análisis competitivo funcionando

### Fase 5: Interfaz y Reportes (2-3 semanas)
- [ ] Desarrollar API REST con FastAPI
- [ ] Crear dashboard interactivo con Streamlit
- [ ] Implementar sistema de reportes
- [ ] Desarrollar visualizaciones del grafo

**Entregables:**
- Dashboard web completo
- API REST documentada
- Sistema de reportes automáticos

### Fase 6: Optimización y Despliegue (1-2 semanas)
- [ ] Optimización de rendimiento
- [ ] Testing completo del sistema
- [ ] Documentación técnica
- [ ] Despliegue en producción

**Entregables:**
- Sistema optimizado y testeado
- Documentación completa
- Despliegue en producción

## Métricas de Éxito del Proyecto

### Métricas Técnicas
- **Tiempo de Crawling**: <5 minutos por 1000 páginas
- **Precisión de Entidades**: >85% accuracy
- **Cobertura de Crawling**: >95% de páginas accesibles
- **Tiempo de Consulta**: <2 segundos para consultas complejas

### Métricas de Negocio
- **Oportunidades Identificadas**: >100 por análisis
- **Implementación de Recomendaciones**: >70% de adopción
- **Mejora en Rankings**: +20% en posiciones promedio
- **Incremento de Tráfico Orgánico**: +30% en 6 meses

### Métricas de Usuario
- **Tiempo de Análisis**: Reducción del 80% vs manual
- **Satisfacción de Usuario**: >4.5/5 en encuestas
- **Adopción de Features**: >80% de funcionalidades usadas
- **Retención**: >90% de usuarios activos mensualmente

## Consideraciones de Seguridad y Ética

### Respeto por Robots.txt
- Verificación automática de robots.txt
- Respeto de directivas de crawling
- Implementación de delays apropiados

### Privacidad y Datos
- No almacenamiento de datos personales
- Anonimización de datos sensibles
- Cumplimiento con GDPR/CCPA

### Rate Limiting Responsable
- Límites conservadores por defecto
- Adaptación automática a respuestas del servidor
- Monitoreo de impacto en sitios target

## Extensibilidad Futura

### Integraciones Planificadas
- Google Search Console API
- Google Analytics 4 API
- Ahrefs/SEMrush APIs
- WordPress/CMS plugins

### Funcionalidades Avanzadas
- Análisis de imágenes con IA
- Procesamiento de contenido de video
- Análisis de Core Web Vitals
- Predicciones de tendencias SEO

### Casos de Uso Adicionales
- Análisis de contenido duplicado
- Optimización para búsqueda por voz
- SEO técnico automatizado
- Monitoreo de cambios algorítmicos

---

**Tiempo Estimado Total**: 12-16 semanas
**Recursos Necesarios**: 1-2 desarrolladores full-time
**Presupuesto APIs**: ~$200-500/mes (OpenAI + servicios cloud)
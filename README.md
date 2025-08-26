# SEO Semantic Analyzer

Herramienta avanzada de análisis de SEO semántico basada en grafos de conocimiento que ayuda a identificar oportunidades accionables para mejorar el SEO semántico de sitios web.

## 🎯 Características Principales

- **Crawling Inteligente**: Rastreo automático de sitios web con extracción de entidades
- **Grafo de Conocimiento**: Neo4j para almacenar relaciones semánticas complejas
- **Análisis SEO Avanzado**: 9 casos de uso especializados para optimización
- **IA Semántica**: Embeddings vectoriales con OpenAI para análisis profundo
- **Dashboard Interactivo**: Interfaz web para visualización y reportes

## 📋 Casos de Uso Implementados

1. **Optimización de Enlaces Internos** - Detecta menciones de entidades sin enlaces
2. **Análisis de Brechas de Contenido** - Identifica temas faltantes vs competidores
3. **Recomendaciones de Schema.org** - Detecta oportunidades de datos estructurados
4. **Expansión de Keywords** - Encuentra nuevas oportunidades basadas en semántica
5. **Análisis de Topic Clusters** - Evalúa cohesión temática
6. **Competencia Semántica** - Benchmark contra competidores
7. **Detección de Canibalización** - Identifica conflictos entre páginas
8. **Optimización de Anchor Text** - Diversificación inteligente
9. **Métricas de Autoridad Temática** - Cálculo de expertise por dominio

## 🛠 Stack Tecnológico

- **Python 3.9+** - Lenguaje principal
- **Neo4j** - Base de datos de grafos para relaciones semánticas
- **Supabase** - Base de datos vectorial para embeddings
- **OpenAI API** - Generación de embeddings y análisis
- **Crawl4AI** - Motor de crawling web avanzado
- **spaCy** - Procesamiento de lenguaje natural
- **FastAPI** - API REST
- **Streamlit** - Dashboard interactivo
- **Docker** - Contenedorización

## 🚀 Instalación Rápida

### Usando Docker (Recomendado)

```bash
# Clonar el repositorio
git clone https://github.com/dvillarrubia/seo-semantic-analyzer.git
cd seo-semantic-analyzer

# Configurar variables de entorno
cp .env.example .env
# Editar .env con tus credenciales

# Construir y ejecutar
docker-compose up --build
```

### Instalación Manual

```bash
# Instalar dependencias
pip install -e .

# Configurar bases de datos
# Seguir instrucciones en docs/setup/

# Ejecutar
python src/main.py
```

## 📊 Estado del Proyecto - Fase 1

### ✅ Completado
- [x] Repositorio base configurado
- [x] Estructura del proyecto definida
- [x] Especificación técnica completa

### 🔄 En Desarrollo
- [ ] Adaptación del crawler base
- [ ] Configuración de Neo4j y Supabase
- [ ] Implementación de extractor de entidades

### 📋 Próximos Pasos
- [ ] Pipeline de procesamiento semántico
- [ ] Motor de análisis SEO
- [ ] Dashboard web
- [ ] Documentación completa

## 📈 Roadmap

### Fase 1: Base (Actual) - 1-2 semanas
- Configuración de infraestructura
- Crawler básico adaptado
- Conexiones de bases de datos

### Fase 2: NLP y Grafo - 2-3 semanas
- Extracción de entidades con spaCy
- Construcción del grafo de conocimiento
- Sistema de embeddings

### Fase 3: Análisis SEO - 3-4 semanas
- Implementación de los 9 casos de uso
- Motor de consultas optimizadas
- Sistema de recomendaciones

### Fase 4: Interfaz - 2-3 semanas
- API REST completa
- Dashboard interactivo
- Sistema de reportes

### Fase 5: Optimización - 1-2 semanas
- Testing y optimización
- Documentación
- Despliegue en producción

## 📚 Documentación

- [Especificación Técnica Completa](docs/seo-semantic-analysis-spec.md)
- [Guía de Instalación](docs/installation.md)
- [API Reference](docs/api.md)
- [Casos de Uso Detallados](docs/use-cases.md)

## 🤝 Contribución

Este proyecto está en desarrollo activo. Las contribuciones son bienvenidas siguiendo el roadmap establecido.

## 📄 Licencia

MIT License - Ver [LICENSE](LICENSE) para más detalles.

---

**🚧 Proyecto en Desarrollo Activo**

Siguiendo metodología por fases para asegurar calidad y funcionalidad completa.
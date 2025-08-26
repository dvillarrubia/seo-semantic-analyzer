FROM python:3.11-slim

# Instalar dependencias del sistema necesarias para el crawling y NLP
RUN apt-get update && apt-get install -y \
    git \
    curl \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Configurar directorio de trabajo
WORKDIR /app

# Copiar archivos de configuración
COPY pyproject.toml ./
COPY requirements.txt* ./

# Instalar dependencias de Python
RUN pip install --no-cache-dir --upgrade pip
RUN pip install --no-cache-dir -e .

# Descargar modelos de spaCy
RUN python -m spacy download es_core_news_sm
RUN python -m spacy download en_core_web_sm

# Copiar código fuente
COPY . .

# Configurar Crawl4AI
RUN crawl4ai-setup

# Exponer puerto
ARG PORT=8051
ENV PORT=${PORT}
EXPOSE ${PORT}

# Configurar usuario no-root por seguridad
RUN useradd -m -u 1000 seoanalyzer
RUN chown -R seoanalyzer:seoanalyzer /app
USER seoanalyzer

# Comando por defecto
CMD ["python", "src/main.py"]
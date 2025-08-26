"""
SEO Semantic Analyzer - Main Entry Point
Adaptado de mcp-crawl4ai-rag para análisis semántico de SEO
"""

import asyncio
import os
from pathlib import Path
from dotenv import load_dotenv
import uvicorn

# Load environment variables
project_root = Path(__file__).resolve().parent.parent
dotenv_path = project_root / '.env'
load_dotenv(dotenv_path, override=True)


async def main():
    """Main entry point for the SEO Semantic Analyzer"""
    print("🚀 Starting SEO Semantic Analyzer...")
    print("📋 Current implementation: Base crawler from mcp-crawl4ai-rag")
    
    # Import the adapted MCP server
    from crawl4ai_mcp import main as mcp_main
    
    # Run the MCP server which contains our base functionality
    await mcp_main()


if __name__ == "__main__":
    print("=" * 60)
    print("🔍 SEO Semantic Analyzer")
    print("📊 Herramienta de Análisis de SEO Semántico")
    print("=" * 60)
    print()
    print("🔄 Fase 1: Configuración Base")
    print("📍 Adaptando crawler base de mcp-crawl4ai-rag")
    print()
    
    asyncio.run(main())
#!/bin/bash
set -e

echo "🚀 Iniciando Qdrant en local..."

# 1️⃣ Crear volumen persistente si no existe
if ! docker volume inspect qdrant_storage >/dev/null 2>&1; then
  echo "📦 Creando volumen qdrant_storage..."
  docker volume create qdrant_storage
else
  echo "✅ Volumen qdrant_storage ya existe."
fi

# 2️⃣ Exportar variable de entorno para el entorno local
export QDRANT_URL=http://localhost:6333
echo "🌐 Variable QDRANT_URL establecida en $QDRANT_URL"

# 3️⃣ Verificar si ya existe un contenedor qdrant en ejecución
if [ "$(docker ps -q -f name=qdrant)" ]; then
  echo "⚙️  Contenedor Qdrant ya está corriendo."
else
  if [ "$(docker ps -aq -f status=exited -f name=qdrant)" ]; then
    echo "♻️  Eliminando contenedor Qdrant anterior..."
    docker rm qdrant >/dev/null
  fi

  echo "🔥 Iniciando nuevo contenedor Qdrant..."
  docker run -d \
    --name qdrant \
    -p 6333:6333 \
    -p 6334:6334 \
    -v qdrant_storage:/qdrant/storage \
    qdrant/qdrant

  echo "✅ Qdrant iniciado correctamente."
fi

# 4️⃣ Verificar estado
echo "🔍 Verificando estado de Qdrant..."
sleep 3
curl -s http://localhost:6333/healthz || echo "❌ No se pudo conectar a Qdrant."

echo "🚀 Listo. Qdrant está disponible en: $QDRANT_URL"


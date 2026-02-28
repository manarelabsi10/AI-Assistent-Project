# Use 3.11 or 3.12 for better compatibility with AI libraries if 3.13 fails
FROM python:3.13-slim

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    curl \
    git \
    python3-magic \
    && rm -rf /var/lib/apt/lists/*

# 1. Install requirements first
COPY requirements.txt ./
RUN pip3 install --no-cache-dir -r requirements.txt

# 2. Copy the entire project (This handles .streamlit and src in one go)
# This prevents the "folder not found" error if .streamlit is missing
COPY . .

# 3. Ensure the /tmp directory is writeable (for ChromaDB)
RUN chmod -R 777 /tmp

EXPOSE 8501

HEALTHCHECK CMD curl --fail http://localhost:8501/_stcore/health

# Use the cleaner Entrypoint
ENTRYPOINT ["streamlit", "run", "src/streamlit_app.py", "--server.port=8501", "--server.address=0.0.0.0"]
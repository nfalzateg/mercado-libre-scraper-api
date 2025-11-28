# Usar imagen base de Python
FROM python:3.11-slim

# Instalar dependencias necesarias para Chrome y scraping
RUN apt-get update && apt-get install -y \
    wget \
    gnupg \
    unzip \
    curl \
    fonts-liberation \
    libatk-bridge2.0-0 \
    libnspr4 \
    libnss3 \
    libgbm1 \
    libgtk-3-0 \
    libxkbcommon0 \
    libxcomposite1 \
    libxdamage1 \
    libxrandr2 \
    libasound2 \
    && rm -rf /var/lib/apt/lists/*

# Instalar Chrome
RUN set -eux; \
    wget -q -O /tmp/google-linux-signing-key.pub https://dl.google.com/linux/linux_signing_key.pub; \
    gpg --dearmor -o /usr/share/keyrings/google-linux-signing-keyring.gpg /tmp/google-linux-signing-key.pub; \
    echo "deb [arch=amd64 signed-by=/usr/share/keyrings/google-linux-signing-keyring.gpg] http://dl.google.com/linux/chrome/deb/ stable main" > /etc/apt/sources.list.d/google-chrome.list; \
    apt-get update; \
    apt-get install -y google-chrome-stable; \
    rm -rf /var/lib/apt/lists/* /tmp/google-linux-signing-key.pub

# Instalar ChromeDriver compatible
RUN apt-get update && apt-get install -y chromium-driver && \
    ln -s /usr/bin/chromedriver /usr/local/bin/chromedriver

# Directorio de trabajo
WORKDIR /app

# Copiar requirements e instalar dependencias Python
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copiar el código
COPY . .

# Variables de entorno
ENV ENVIRONMENT=production
ENV PYTHONUNBUFFERED=1

# Exponer puerto
EXPOSE 8000

# Comando de ejecución
CMD ["python", "main.py"]

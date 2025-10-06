FROM python:3.12-slim

# Install system dependencies in a single layer
RUN apt-get update && apt-get install -y \
    build-essential \
    libyaml-dev \
    && rm -rf /var/lib/apt/lists/* \
    && apt-get clean

# Install pipenv early for better caching
RUN pip3 install --no-cache-dir pipenv

# Set up working directory
RUN mkdir /mkdocs
WORKDIR /mkdocs

# Copy Pipfile first
COPY Pipfile ./

# Generate/update Pipfile.lock and install dependencies
# This handles cases where Pipfile.lock is missing or outdated
RUN pipenv lock && pipenv install --system --clear

# Copy Pipfile.lock back to host context is optional
# (it will be regenerated inside container anyway)

# Copy application files (separate layer for better caching)
COPY ./docs ./docs/
COPY ./entrypoint.sh /

ENV TEMPLATE_VER=0.0.1

EXPOSE 8000

WORKDIR /app
# Copy mkdocs.yml to the /app directory where the entrypoint expects it
COPY ./mkdocs.yml ./
ENTRYPOINT ["/entrypoint.sh"]

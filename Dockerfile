# Monolith: Vite frontend + Express API. Build from repo root.

# --- Stage 1: build the SPA (Vite) ---
# Produces static HTML/JS/CSS under frontend/dist.
FROM node:26.15.1 AS frontend-build
# Enable corepack to make pnpm available
RUN corepack enable
WORKDIR /app/frontend
COPY frontend/package.json frontend/pnpm-lock.yaml ./
RUN pnpm install
COPY frontend/ ./
# Empty = browser calls /api on the same host as the page.
ENV VITE_API_URL=
# Public Clerk key is embedded in client JS.
ARG VITE_CLERK_PUBLISHABLE_KEY
ENV VITE_CLERK_PUBLISHABLE_KEY=$VITE_CLERK_PUBLISHABLE_KEY
RUN pnpm build

# --- Stage 2: build the API bundle ---
# This backend is ESM TypeScript, so pnpm build copies src/ to dist/.
FROM node:26.15.1 AS backend-build
# Enable corepack to make pnpm available
RUN corepack enable
WORKDIR /app
COPY backend/package.json backend/pnpm-lock.yaml ./
RUN pnpm install
COPY backend/ ./
RUN pnpm build

# --- Stage 3: runtime image (only prod deps + built assets) ---
# Express serves API routes and static files from public/.
FROM node:26.15.1 AS runner
# Enable corepack to make pnpm available
RUN corepack enable
WORKDIR /app
ENV NODE_ENV=production
ENV PORT=3001

COPY backend/package.json backend/pnpm-lock.yaml ./
RUN pnpm install --prod --frozen-lockfile

COPY --from=backend-build /app/dist ./dist
COPY --from=frontend-build /app/frontend/dist ./public

EXPOSE 3001
USER node

CMD ["node", "dist/index.ts"]
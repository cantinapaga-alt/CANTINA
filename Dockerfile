# ─── Stage 1: Build ───────────────────────────────────────────────────────────
FROM node:24-slim AS builder

# Install pnpm
RUN corepack enable && corepack prepare pnpm@latest --activate

WORKDIR /app

# Copy workspace config files
COPY package.json pnpm-workspace.yaml pnpm-lock.yaml .npmrc* ./
COPY tsconfig.json tsconfig.base.json* tsconfig_base.json* ./

# Copy all workspace packages
COPY lib/ ./lib/
COPY artifacts/ ./artifacts/

# Install dependencies
RUN pnpm install --frozen-lockfile

# Build all packages
RUN pnpm run build

# ─── Stage 2: Production ──────────────────────────────────────────────────────
FROM node:24-slim AS runner

RUN corepack enable && corepack prepare pnpm@latest --activate

WORKDIR /app

ENV NODE_ENV=production

# Copy workspace config
COPY package.json pnpm-workspace.yaml pnpm-lock.yaml .npmrc* ./
COPY tsconfig.json tsconfig.base.json* tsconfig_base.json* ./

# Copy source (needed for runtime resolution in workspaces)
COPY lib/ ./lib/
COPY artifacts/ ./artifacts/

# Install production dependencies only
RUN pnpm install --frozen-lockfile --prod

# Copy built artifacts from builder stage
COPY --from=builder /app/artifacts/api-server/dist ./artifacts/api-server/dist
COPY --from=builder /app/artifacts/cantina/dist ./artifacts/cantina/dist

EXPOSE 5000

# Start the API server (serves both API and static frontend)
CMD ["node", "artifacts/api-server/dist/index.js"]

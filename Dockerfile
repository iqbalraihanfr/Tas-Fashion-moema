# syntax=docker/dockerfile:1
FROM node:24-bookworm-slim AS build
RUN npm i -g pnpm@10.30.1
WORKDIR /app
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN pnpm install --frozen-lockfile
COPY . .
# Next.js writes NEXT_PUBLIC_* into the browser bundle, so these are public values, not secrets.
ARG NEXT_PUBLIC_APP_URL
ARG NEXT_PUBLIC_SUPABASE_URL
ARG NEXT_PUBLIC_SUPABASE_ANON_KEY
# lib/supabase-admin.ts refuses to load without a key. The real one is only on the server.
RUN SUPABASE_SERVICE_ROLE_KEY=not-used-at-build NEXT_TELEMETRY_DISABLED=1 pnpm build

FROM node:24-bookworm-slim
WORKDIR /app
# MALLOC_ARENA_MAX keeps sharp from holding on to memory on glibc.
ENV NODE_ENV=production NEXT_TELEMETRY_DISABLED=1 HOSTNAME=0.0.0.0 PORT=3000 MALLOC_ARENA_MAX=2
COPY --from=build --chown=node:node /app/.next/standalone ./
COPY --from=build --chown=node:node /app/.next/static ./.next/static
COPY --from=build --chown=node:node /app/public ./public
USER node
EXPOSE 3000
CMD ["node", "server.js"]

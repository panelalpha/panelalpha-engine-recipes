# The GymSynk web app: apps/web, a Next.js frontend in a pnpm workspace whose
# only member it is. next.config.ts proxies /api/v1/* to INTERNAL_API_URL and
# Next evaluates that rewrite during `next build`, so the API address is a
# build argument here rather than a runtime variable.
FROM node:22-bookworm-slim AS build
# corepack resolves the version over the network; a build that lost one request
# retries rather than failing the whole deploy.
RUN corepack enable \
    && for attempt in 1 2 3; do corepack prepare pnpm@10 --activate && break; sleep 5; done \
    && pnpm --version
WORKDIR /src
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
COPY apps/web/package.json apps/web/
# Same flags the engine's own Node build uses: pnpm blocks dependency build
# scripts unless allowed, and this tree has packages that need them.
RUN pnpm install --frozen-lockfile --dangerously-allow-all-builds
COPY apps/web/ apps/web/
ARG INTERNAL_API_URL=http://api:8080/api/v1
ENV INTERNAL_API_URL=${INTERNAL_API_URL}
RUN pnpm --filter web build

FROM node:22-bookworm-slim
WORKDIR /app
COPY --from=build /src /app
WORKDIR /app/apps/web
ENV NODE_ENV=production
EXPOSE 3000
CMD ["npx", "next", "start", "-H", "0.0.0.0", "-p", "3000"]

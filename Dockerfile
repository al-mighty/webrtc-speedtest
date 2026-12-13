FROM node:22-alpine AS deps
RUN corepack enable && corepack prepare pnpm@10.18.0 --activate
WORKDIR /app
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./

FROM deps AS build
RUN pnpm install --frozen-lockfile
COPY . .
ENV NEXT_TELEMETRY_DISABLED=1
RUN pnpm build && pnpm exec tsc server.ts --outDir /compiled --esModuleInterop --module commonjs --target ES2022 --skipLibCheck
# Next loads the default export of a native ES module.
RUN pnpm exec tsc next.config.ts --outDir /compiled --module ESNext --moduleResolution bundler --target ES2022 --skipLibCheck && \
    mv /compiled/next.config.js /compiled/next.config.mjs && rm -rf .next/cache

# The custom WebSocket server needs Next at runtime, but not the SWC compiler.
FROM deps AS production
RUN pnpm install --prod --no-optional --frozen-lockfile && find node_modules -type f \( -name '*.d.ts' -o -name '*.map' \) -delete

FROM node:22-alpine
WORKDIR /app
ENV PORT=3005 NODE_ENV=production NEXT_TELEMETRY_DISABLED=1
COPY --from=production /app/node_modules ./node_modules
COPY --from=build /app/package.json ./
COPY --from=build /compiled/ ./
COPY --from=build /app/public ./public
COPY --from=build --chown=node:node /app/.next ./.next
USER node
EXPOSE 3005
CMD ["node", "server.js"]

# The image of Backstage: built by the deploy workflow from this file, with the folder services/backstage as the context.
# Both stages start from the same Node image, pinned by digest (the tag is only a reading aid).
FROM node:24-trixie-slim@sha256:dba4ec110a0d6a2f5c030319586a231e634325e344b80577e25f9cbf303aa6f7 AS build

RUN apt-get update && apt-get install -y --no-install-recommends python3 make g++ libsqlite3-dev && rm -rf /var/lib/apt/lists/*
RUN corepack enable
WORKDIR /app
COPY app/ ./
RUN yarn install --immutable
RUN yarn tsc
RUN yarn backstage-cli repo build --all

FROM node:24-trixie-slim@sha256:dba4ec110a0d6a2f5c030319586a231e634325e344b80577e25f9cbf303aa6f7

RUN apt-get update && apt-get install -y --no-install-recommends libsqlite3-dev python3 make g++ && rm -rf /var/lib/apt/lists/*
RUN corepack enable
USER node
WORKDIR /app
ENV NODE_ENV=production
COPY --from=build --chown=node:node /app/.yarnrc.yml /app/package.json /app/yarn.lock /app/backstage.json ./
COPY --from=build --chown=node:node /app/packages/backend/dist/skeleton.tar.gz ./
RUN tar xzf skeleton.tar.gz && rm skeleton.tar.gz
RUN yarn workspaces focus --all --production && rm -rf "$(yarn cache clean)"
COPY --from=build --chown=node:node /app/packages/backend/dist/bundle.tar.gz ./
RUN tar xzf bundle.tar.gz && rm bundle.tar.gz
COPY --chown=node:node app/app-config.yaml ./
COPY --chown=node:node templates ./templates
EXPOSE 7007
CMD ["node", "packages/backend", "--config", "app-config.yaml"]

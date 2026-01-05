FROM node:18-alpine as production-dependencies
WORKDIR /nodejs
COPY package.json package.json
RUN npm install --production

FROM node:18-alpine as build-dependencies
WORKDIR /nodejs
COPY package.json package.json
RUN npm install --production

FROM node:18-alpine as builder
WORKDIR /nodejs
COPY --from=build-dependencies /nodejs/node_modules node_modules
COPY . .
RUN npm run build

FROM node:18-alpine
WORKDIR /nodejs
COPY --from=production-dependencies /nodejs .
COPY --from=builder /nodejs/dist /nodejs/dist
COPY ./resources/consul /resources/consul
CMD [ "node", "dist/index.js" ]

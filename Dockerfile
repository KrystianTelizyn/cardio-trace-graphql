FROM hasura/graphql-engine:v2.46.0.cli-migrations-v3
COPY metadata /hasura-metadata
ENV HASURA_GRAPHQL_METADATA_DIR=/hasura-metadata
CMD ["graphql-engine", "serve"]

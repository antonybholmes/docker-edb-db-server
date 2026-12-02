set -o allexport
source .env
set +o allexport

eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519
ssh-add -l

# using --build forces entire image rebuild

# start postgres
docker compose up -d --no-deps --build edb-db
#docker compose up -d --no-deps --build pgadmin4
docker compose up -d --no-deps --build edb-mail-server
 
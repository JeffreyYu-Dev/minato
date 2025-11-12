Deliverable 2 youtube link: https://youtu.be/CAYz7vPHE30

should watch in 1.5-2x speed lol


if you want to run the backend

1. Download nodejs
2. Download bunjs(optional, it's just a lot faster)
3. configure .env file
    you will need to create an upstash account, and neon account, and put your credentials into the .env

Example .env
# DATABASE URL
DATABASE_URL=""

# APP
PORT=3000

# secrets jwt
ACCESS_TOKEN_SECRET=""
REFRESH_TOKEN_SECRET=""


# password hash
SALT_ROUNDS=10

# REDIS CACHE
REDIS_URL=""

To run the server run the command 
bun dev
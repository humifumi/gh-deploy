FROM alpine:3.20

RUN apk add --no-cache bash git ca-certificates

WORKDIR /workspace
COPY deploy-gh-pages.sh /usr/local/bin/deploy-gh-pages
RUN chmod +x /usr/local/bin/deploy-gh-pages

ENTRYPOINT ["deploy-gh-pages"]

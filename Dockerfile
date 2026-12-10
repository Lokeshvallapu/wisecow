FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y --no-install-recommends fortune-mod fortunes-min cowsay netcat-openbsd && \
    rm -rf /var/lib/apt/lists/*

ENV PATH="/usr/games:${PATH}"

RUN useradd -m -u 1001 wisecow
WORKDIR /app
COPY wisecow.sh .
RUN sed -i 's/\r$//' wisecow.sh && chmod +x wisecow.sh && chown -R wisecow:wisecow /app
USER wisecow

EXPOSE 4499
CMD ["./wisecow.sh"]

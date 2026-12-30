FROM ubuntu:26.04

WORKDIR /tools

ENV ROBOT=v1.9.11
ARG ROBOT_JAR=https://github.com/ontodev/robot/releases/download/$ROBOT/robot.jar
ENV ROBOT_JAR=${ROBOT_JAR}

RUN apt-get update &&\
  apt-get upgrade -y &&\
  apt-get install -y --no-install-recommends make \
    openjdk-11-jre-headless \
    unzip \
    rsync \
    curl

RUN curl -L $ROBOT_JAR -o /tools/robot.jar &&\
    curl -L https://raw.githubusercontent.com/ontodev/robot/$ROBOT/bin/robot -o /tools/robot && \
    chmod +x /tools/robot && \
    chmod +x /tools/robot.jar
  
ENV PATH="/tools/:$PATH"
RUN echo "Keep me in sync with obolibrary/odkfull!"
CMD [ "robot", "-h" ]

# Image metadata
ARG BUILD_DATE
ARG BUILD_REVISION
LABEL org.opencontainers.image.created="${BUILD_DATE}" \
      org.opencontainers.image.revision="${BUILD_REVISION}" \
      org.opencontainers.image.authors="Damien Goutte-Gattat <dgouttegattat@incenp.org>, Nicolas Matentzoglu <nicolas.matentzoglu@gmail.com>" \
      org.opencontainers.image.url="https://incatools.github.io/ontology-development-kit/" \
      org.opencontainers.image.source="https://github.com/INCATools/ontology-development-kit/" \
      org.opencontainers.image.version="${ROBOT}" \
      org.opencontainers.image.vendor="OBO Foundry" \
      org.opencontainers.image.licenses="BSD-3-Clause" \
      org.opencontainers.image.title="Ontology Development Kit ROBOT Image" \
      org.opencontainers.image.description="The Ontology Development Kit Robot image provides a ready-to-use version of the ROBOT tool."

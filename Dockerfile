# Final ODK image
# (built upon the odklite image)
ARG ODKLITE_TAG=latest
FROM obolibrary/odklite:${ODKLITE_TAG}

WORKDIR /odk

ARG ODK_VERSION 0.0.0
ENV ODK_VERSION=$ODK_VERSION

# Software versions
ENV JENA_VERSION=6.2.0
ENV SCALA_CLI_VERSION=1.17.1
ENV OWLTOOLS_VERSION=2020-04-06
ENV YQ_VERSION=4.55.1

# Avoid repeated downloads of script dependencies by mounting the local coursier cache:
# docker run -v $HOME/.coursier/cache/v1:/odk/tools/.coursier-cache ...
ENV COURSIER_CACHE="/odk/tools/.coursier-cache"

# Install tools provided by Ubuntu.
RUN apt-get update && DEBIAN_FRONTEND="noninteractive" apt-get install -y --no-install-recommends  \
    build-essential \
    openssh-client \
    openjdk-21-jdk-headless \
    maven \
    python3-dev \
    subversion \
    automake \
    aha \
    dos2unix \
    libjson-perl \
    libbusiness-isbn-perl \
    pkg-config \
    xlsx2csv \
    nodejs \
    npm \
    graphviz \
    python3-psycopg2 \
    just

# Install run-time dependencies for Soufflé.
RUN DEBIAN_FRONTEND="noninteractive" apt-get install -y --no-install-recommends \
        g++ \
        libffi-dev \
        libncurses5-dev \
        libsqlite3-dev \
        mcpp \
        zlib1g-dev

# Copy everything that we have prepared in the builder image.
COPY --from=obolibrary/odkbuild:latest /staging/full /

# Install OWLTOOLS.
RUN wget -nv https://github.com/owlcollab/owltools/releases/download/$OWLTOOLS_VERSION/owltools \
        -O /odk/tools/owltools.jar && \
    echo "#!/bin/sh" > /odk/bin/owltools && \
    echo "exec java \$JAVA_OPTS -DentityExpansionLimit=4086000 -Djava.awt.headless=true -jar /odk/tools/owltools.jar \"\$@\"" >> /odk/bin/owltools && \
    echo "#!/bin/sh" > /odk/bin/ontology-release-runner && \
    echo "exec java \$JAVA_OPTS -cp /odk/tools/owltools.jar owltools.ontologyrelease.OboOntologyReleaseRunner \"\$@\"" >> /odk/bin/ontology-release-runner && \
    chmod 755 /odk/bin/owltools && \
    chmod 755 /odk/bin/ontology-release-runner

# Install Jena.
RUN wget -nv http://archive.apache.org/dist/jena/binaries/apache-jena-$JENA_VERSION.tar.gz -O- | tar xzC /odk/tools && \
    mv /odk/tools/apache-jena-$JENA_VERSION /odk/tools/apache-jena && \
    find /odk/tools/apache-jena/bin -type f -executable -exec ln -s {} /odk/bin \;

# Install Scala-CLI
RUN wget -nv https://github.com/VirtusLab/scala-cli/releases/download/v$SCALA_CLI_VERSION/scala-cli.jar \
        -O /odk/tools/scala-cli.jar && \
    echo "#!/bin/sh" > /odk/bin/scala-cli && \
    echo "exec java \$JAVA_OPTS -jar /odk/tools/scala-cli.jar \"\$@\"" >> /odk/bin/scala-cli && \
    chmod 0755 /odk/bin/scala-cli

# Install obographviz
RUN npm install -g obographviz && \
    chown -R root:root /usr/local/lib/node_modules

# Install Mike Farah's (mf) YQ command-line YAML, JSON and XML processor
ARG TARGETARCH
RUN if [ "$TARGETARCH" = "amd64" ]; then \
        wget -nv https://github.com/mikefarah/yq/releases/download/v$YQ_VERSION/yq_linux_amd64 -O /odk/bin/yq-mf && \
        chmod 0755 /odk/bin/yq-mf ; \
    elif [ "$TARGETARCH" = "arm64" ]; then \
        wget -nv https://github.com/mikefarah/yq/releases/download/v$YQ_VERSION/yq_linux_arm64 -O /odk/bin/yq-mf && \
        chmod 0755 /odk/bin/yq-mf ; \
    else \
        echo "Unsupported TARGETARCH: $TARGETARCH" && exit 1 ; \
    fi


# Image metadata
# We inherit most of the metadata from the ODK Lite image.
ARG BUILD_DATE
ARG BUILD_REVISION
LABEL org.opencontainers.image.created="${BUILD_DATE}" \
      org.opencontainers.image.revision="${BUILD_REVISION}" \
      org.opencontainers.image.title="Ontology Development Kit Full Image" \
      org.opencontainers.image.description="The Ontology Development Kit Full Image (ODK Full) provides a complete set of tools for ontology development and maintenance."

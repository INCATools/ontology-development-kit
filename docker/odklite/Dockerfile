FROM ubuntu:26.04

ENV ROBOT_VERSION=1.9.11
ENV DOSDP_VERSION=0.20.0
ENV RELATION_GRAPH=2.3.4
ENV DICER_VERSION=0.2.3
ENV ODK_ROBOT_PLUGIN_VERSION=0.3.3
ENV SSSOM_JAVA_VERSION=1.13.5
ENV KGCL_JAVA_VERSION=1.0.5

WORKDIR /odk
ENV JAVA_HOME="/usr"
ENV LC_ALL=C.UTF-8
ENV LANG=C.UTF-8
ENV PATH="/odk/bin:$PATH"

ARG ODK_VERSION=0.0.0
ENV ODK_VERSION=$ODK_VERSION

ARG ROBOT_JAR=https://github.com/ontodev/robot/releases/download/v$ROBOT_VERSION/robot.jar
ENV ROBOT_JAR=$ROBOT_JAR

# Image metadata
ARG BUILD_DATE
ARG BUILD_REVISION
LABEL org.opencontainers.image.created="${BUILD_DATE}" \
      org.opencontainers.image.revision="${BUILD_REVISION}" \
      org.opencontainers.image.authors="Damien Goutte-Gattat <dgouttegattat@incenp.org>, Nicolas Matentzoglu <nicolas.matentzoglu@gmail.com>" \
      org.opencontainers.image.url="https://incatools.github.io/ontology-development-kit/" \
      org.opencontainers.image.source="https://github.com/INCATools/ontology-development-kit/" \
      org.opencontainers.image.version="${ODK_VERSION}" \
      org.opencontainers.image.vendor="OBO Foundry" \
      org.opencontainers.image.licenses="BSD-3-Clause" \
      org.opencontainers.image.title="Ontology Development Kit Lite Image" \
      org.opencontainers.image.description="The Ontology Development Kit Lite Image (ODK Lite) provides a minimal set of tools for ontology development and maintenance."

# Install base tools from Ubuntu.
RUN apt-get update && \
    DEBIAN_FRONTEND="noninteractive" apt-get install -y --no-install-recommends \
        git \
        openjdk-21-jre-headless \
        python3-pip \
        python-is-python3 \
        python3-six \
        python3-typing-extensions \
        make \
        unzip \
        wget \
        curl \
        jq \
        rsync \
        time \
        sudo \
        sqlite3 \
        gh

# Install Python environment (copied over from the builder image).
COPY --from=obolibrary/odkbuild:latest /staging/lite /

# Create base directories
RUN mkdir -p /odk/tools /odk/resources/robot/plugins /odk/bin

# Install ROBOT.
RUN wget -nv $ROBOT_JAR \
        -O /odk/tools/robot.jar && \
    echo "#!/bin/sh" > /odk/bin/robot && \
    echo "exec java \$JAVA_OPTS -jar /odk/tools/robot.jar \"\$@\"" >> /odk/bin/robot && \
    chmod 755 /odk/bin/robot && \
    wget -nv https://raw.githubusercontent.com/ontodev/robot/v$ROBOT_VERSION/robot-core/src/main/resources/report_profile.txt \
        -O /odk/resources/robot/profile.txt

# Install DOSDPTOOLS.
RUN wget -nv https://github.com/INCATools/dosdp-tools/releases/download/v$DOSDP_VERSION/dosdp-tools-$DOSDP_VERSION.tgz && \
    tar zxf dosdp-tools-$DOSDP_VERSION.tgz && \
    mv dosdp-tools-$DOSDP_VERSION/lib /odk/tools/dosdp-tools && \
    rm -rf dosdp-tools-$DOSDP_VERSION dosdp-tools-$DOSDP_VERSION.tgz && \
    echo "#!/bin/sh" > /odk/bin/dosdp-tools && \
    echo -n "exec java \$JAVA_OPTS -cp \"" >> /odk/bin/dosdp-tools && \
    ls /odk/tools/dosdp-tools | while read jar ; do \
        echo "/odk/tools/dosdp-tools/$jar" ; \
    done | tr '\n' ':' >> /odk/bin/dosdp-tools && \
    echo "\" org.monarchinitiative.dosdp.cli.Main \"\$@\"" >> /odk/bin/dosdp-tools && \
    chmod 755 /odk/bin/dosdp-tools && \
    wget -nv --no-check-certificate https://raw.githubusercontent.com/INCATools/dead_simple_owl_design_patterns/master/src/simple_pattern_tester.py \
        -O /odk/bin/simple_pattern_tester.py && \
    chmod 755 /odk/bin/simple_pattern_tester.py

# Install ODK plugin for ROBOT
RUN wget -nv -O /odk/resources/robot/plugins/odk.jar https://github.com/INCATools/odk-robot-plugin/releases/download/odk-robot-plugin-$ODK_ROBOT_PLUGIN_VERSION/odk.jar

# Install SSSOM-Java (CLI tool & ROBOT plugin)
RUN wget -nv -O /odk/resources/robot/plugins/sssom.jar https://github.com/gouttegd/sssom-java/releases/download/sssom-java-$SSSOM_JAVA_VERSION/sssom-robot-plugin-$SSSOM_JAVA_VERSION.jar && \
    wget -nv -O /odk/bin/sssom-cli https://github.com/gouttegd/sssom-java/releases/download/sssom-java-$SSSOM_JAVA_VERSION/sssom-cli && \
    chmod +x /odk/bin/sssom-cli

# Install KGCL ROBOT plugin
RUN wget -nv -O /odk/resources/robot/plugins/kgcl.jar https://github.com/gouttegd/kgcl-java/releases/download/kgcl-java-$KGCL_JAVA_VERSION/kgcl-robot-plugin-$KGCL_JAVA_VERSION.jar

# Install relation-graph
RUN wget -nv https://github.com/balhoff/relation-graph/releases/download/v$RELATION_GRAPH/relation-graph-cli-$RELATION_GRAPH.tgz && \
    tar -zxvf relation-graph-cli-$RELATION_GRAPH.tgz && \
    mv relation-graph-cli-$RELATION_GRAPH/lib /odk/tools/relation-graph && \
    rm -rf relation-graph-cli-$RELATION_GRAPH relation-graph-cli-$RELATION_GRAPH.tgz && \
    echo "#!/bin/sh" > /odk/bin/relation-graph && \
    echo -n "exec java \$JAVA_OPTS -cp \"" >> /odk/bin/relation-graph && \
    ls /odk/tools/relation-graph | while read jar ; do \
        echo "/odk/tools/relation-graph/$jar" ; \
    done | tr '\n' ':' >> /odk/bin/relation-graph && \
    echo "\" org.renci.relationgraph.Main \"\$@\"" >> /odk/bin/relation-graph && \
    chmod 755 /odk/bin/relation-graph

# Install the Dicer CLI tool
RUN wget -nv https://github.com/gouttegd/dicer/releases/download/dicer-$DICER_VERSION/dicer-cli \
        -O /odk/bin/dicer-cli && \
    chmod +x /odk/bin/dicer-cli

# Make sure we run under an existing user account with UID/GID
# matching the UID/GID of the calling user
COPY --chmod=755 scripts/entrypoint.sh /usr/local/sbin/odkuser-entrypoint.sh
ENTRYPOINT ["/usr/local/sbin/odkuser-entrypoint.sh"]

# Misc tweaks:
# - disable secure_path (we want to be able to use sudo with our custom PATH)
# - remove default user account (we create our own)
# - force Git to accept working on a repository owned by someone else
# - force pip to accept install packages in the system environment
RUN sed -i '/secure_path/d' /etc/sudoers && \
    userdel -r ubuntu && \
    echo "[safe]\n    directory = *" >> /etc/gitconfig && \
    echo "[global]\nbreak-system-packages = true" > /etc/pip.conf

# Install a script that provides information about the ODK and its tools
COPY --chmod=755 scripts/odk-info.sh /odk/bin/odk-info
RUN sed -i s/@@ODK_IMAGE_VERSION@@/$ODK_VERSION/ /odk/bin/odk-info

# Install a helper script to launch a repository update
COPY --chmod=755 scripts/update_repo.sh /odk/bin/update_repo

# Install the OBO extended prefix map
COPY resources/obo.epm.json /odk/resources

# Install anything that may be missing from ODK-Core
RUN odk install /odk

# Compatibility layer for work with pre-1.7 repositories.
# (1) We need symlinks for several files and directories that have
#     changed in 1.7 but which have been hardcoded in several places in
#     pre-1.7 repos:
#     (a) the `odk` script;
#     (b) the directory containing the ROBOT plugins;
#     (c) the directory containing the templates.
RUN mkdir -p /tools && \
    ln -s /usr/local/bin/odk /tools/odk.py && \
    ln -s /usr/local/bin/odk /odk/bin/odk.py && \
    ln -s /odk/resources/robot/plugins /tools/robot-plugins && \
    ln -s /usr/local/lib/python3.14/dist-packages/incatools/odk/templates /tools/templates

# (2) We need wrappers for old individual scripts that have been
#     consolidated into `odk-helper`.
COPY --chmod=755 scripts/compat-check-rdfxml.sh /odk/bin/check-rdfxml
COPY --chmod=755 scripts/compat-context2csv.sh /odk/bin/context2csv

# ODK workflows need to know where to find the resources
ENV ODK_RESOURCES_DIR=/odk/resources

# Run the ODK-Core by default
CMD [ "odk" ]

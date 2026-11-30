#Download the base image from repository
ARG BASE_REPO
ARG BASE_TAG
FROM ${BASE_REPO}/temnubi9jdk11:${BASE_TAG}
#Define environment variables storing versions of different Software used throughout this dockerfile
ENV ZULU_JRE_VERSION="zulu11.60.19-ca-jre11.0.17"

ARG artifactid
ARG java_options
ARG java_args

ENV artifactid ${artifactid}
ENV java_options ${java_options}
ENV java_args ${java_args}

WORKDIR /app
RUN groupadd -r desuser && useradd -ms /bin/bash -r -g desuser desuser

RUN mkdir -p /app/logs
RUN chmod 777 /app/logs


COPY --chown=desuser:desuser jacocoagent/jacocoagent.jar /app
COPY --chown=desuser:desuser bin/security/des-api/keystore/des-api-https.p12 /app
COPY --chown=desuser:desuser ${artifactid}.jar /app
RUN chown desuser:desuser /app/logs
USER desuser
ENTRYPOINT exec java ${java_options} -jar /app/${artifactid}.jar ${java_args}



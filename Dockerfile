FROM alpine:latest

RUN apk update \
 && apk add \
        bash \
        build-base \
        coreutils \
        perl \
        perl-dev \
        perl-app-cpanminus \
        vim \
        wget \
 && cpanm -n Template::Toolkit::Simple \
 && true

WORKDIR /host

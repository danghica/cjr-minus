FROM ubuntu:22.04 AS compiler
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl python3 gcc g++ binutils libtinfo5 libtinfo6 libncurses5 libxml2 libssl3 \
    && rm -rf /var/lib/apt/lists/*
ARG CANGJIE_URL="https://cangjie-lang.cn/v1/files/auth/downLoad?nsId=142267&fileName=cangjie-sdk-linux-x64-1.0.5.tar.gz&objectKey=698acf46bd66ae22b62330b0"
RUN curl --fail --location --retry 3 "$CANGJIE_URL" -o /tmp/cangjie.tar.gz \
    && echo 'bacad84df8e0281c5395bab4c40e481e3ea6cc712eed5c953903b0d561a14562  /tmp/cangjie.tar.gz' | sha256sum -c - \
    && tar -xzf /tmp/cangjie.tar.gz -C /opt && rm /tmp/cangjie.tar.gz
ENV CANGJIE_HOME=/opt/cangjie PATH="/opt/cangjie/bin:${PATH}" \
    LD_LIBRARY_PATH=/opt/cangjie/runtime/lib/linux_x86_64_cjnative SALTPLAYER_BUILD=/app/build
WORKDIR /app
COPY player.cj ./
COPY hosted/CloudHost.cj hosted/build_controller.py hosted/
RUN python3 hosted/build_controller.py

FROM python:3.12-slim-bookworm
RUN apt-get update && apt-get install -y --no-install-recommends ffmpeg libatomic1 libstdc++6 libgcc-s1 util-linux \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --system --uid 10001 --create-home saltplayer
WORKDIR /app
COPY hosted/requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt
COPY --from=compiler /app/build/cloud-controller build/cloud-controller
COPY --from=compiler /opt/cangjie/runtime/lib/linux_x86_64_cjnative /opt/cangjie/runtime/lib/linux_x86_64_cjnative
COPY --from=compiler /opt/cangjie/LICENSE /opt/cangjie/LICENSE
COPY --from=compiler /opt/cangjie/Open_Source_Software_Notice.docx /opt/cangjie/Open_Source_Software_Notice.docx
COPY hosted hosted
COPY ui ui
ENV LD_LIBRARY_PATH=/opt/cangjie/runtime/lib/linux_x86_64_cjnative \
    SALTPLAYER_HOME=/data SALTPLAYER_CONTROLLER=/app/build/cloud-controller \
    COOKIE_SECURE=1 LIBRARY_QUOTA_MB=700 MAX_UPLOAD_MB=250 PYTHONUNBUFFERED=1 PORT=8080
RUN echo '/opt/cangjie/runtime/lib/linux_x86_64_cjnative' > /etc/ld.so.conf.d/cangjie.conf && ldconfig \
    && chmod -R a+rX /app /opt/cangjie
EXPOSE 8080
CMD ["sh", "hosted/start.sh"]

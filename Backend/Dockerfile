# ---- build ---------------------------------------------------------------
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /src
# Corporate/campus proxy support: Maven ignores HTTP(S)_PROXY, so when one is passed as a build arg
# (docker build --build-arg HTTPS_PROXY=http://host:port) generate a matching ~/.m2/settings.xml. No-op otherwise.
RUN P="${HTTPS_PROXY:-${https_proxy:-${HTTP_PROXY:-${http_proxy:-}}}}"; if [ -n "$P" ]; then HP="${P#*://}"; HP="${HP%%/*}"; HP="${HP##*@}"; H="${HP%%:*}"; PT="${HP##*:}"; [ "$PT" = "$HP" ] && PT=3128; mkdir -p /root/.m2; printf '<settings><proxies><proxy><id>p-https</id><active>true</active><protocol>https</protocol><host>%s</host><port>%s</port><nonProxyHosts>localhost|127.0.0.1</nonProxyHosts></proxy><proxy><id>p-http</id><active>true</active><protocol>http</protocol><host>%s</host><port>%s</port><nonProxyHosts>localhost|127.0.0.1</nonProxyHosts></proxy></proxies></settings>' "$H" "$PT" "$H" "$PT" > /root/.m2/settings.xml; echo "Maven proxy: $H:$PT"; fi
COPY pom.xml .
RUN mvn -B -ntp -q dependency:resolve
COPY src ./src
RUN mvn -B -ntp -q package -DskipTests && cp target/platformops-api-*.jar /src/app.jar

# ---- runtime -------------------------------------------------------------
FROM eclipse-temurin:21-jre-alpine
RUN addgroup -S app && adduser -S app -G app && apk add --no-cache curl
WORKDIR /app
COPY --from=build /src/app.jar app.jar
USER app
EXPOSE 8081
ENV JAVA_OPTS="-XX:MaxRAMPercentage=75 -XX:+ExitOnOutOfMemoryError"
HEALTHCHECK --interval=15s --timeout=3s --start-period=60s --retries=5 \
  CMD curl -fsS http://localhost:8081/actuator/health/readiness || exit 1
ENTRYPOINT ["sh", "-c", "exec java $JAVA_OPTS -jar /app/app.jar"]

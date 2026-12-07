FROM eclipse-temurin:21-jdk-alpine-3.22 AS build
RUN apk add --no-cache maven
WORKDIR /app
COPY pom.xml .
COPY src src
RUN mvn -B package
RUN jlink --add-modules java.base,java.compiler,java.desktop,java.instrument,java.logging,java.management,java.naming,java.net.http,java.security.jgss,java.security.sasl,java.sql,java.xml,jdk.crypto.ec,jdk.management,jdk.management.agent,jdk.unsupported \
    --strip-debug --no-man-pages --no-header-files --compress=2 --output /jre

FROM alpine:3.22
RUN apk add --no-cache libstdc++ zlib ca-certificates fontconfig freetype \
    && adduser -D -u 10001 app
COPY --from=build /jre /opt/java
COPY --from=build /app/target/sentiment-1.0.0.jar /app/app.jar
USER 10001
EXPOSE 8080
ENTRYPOINT ["/opt/java/bin/java", "-XX:MaxRAMPercentage=65", "-XX:ActiveProcessorCount=2", "-jar", "/app/app.jar"]

# The GymSynk API: Kotlin on Spring Boot, apps/api, built with the
# repository's own Gradle wrapper (gradle/wrapper, Gradle 9.5.1). The
# repository ships no production Dockerfile, and the setup-cli.sh its README
# points at is not in the tree, so this is the only build of it there is.
#
# application-panelalpha.yml is the API's prod profile: the repository's
# application.yml carries the server path and the mail host, and everything
# that differs per install (datasource, Redis, JWT secret, the app.* values
# that otherwise live only in application-dev.yml) is in that file, read from
# the container's environment.
FROM eclipse-temurin:21-jdk AS build
WORKDIR /src
COPY apps/api/ ./
RUN chmod +x gradlew \
    && ./gradlew --no-daemon --console=plain bootJar \
    && find build/libs -maxdepth 1 -name '*.jar' ! -name '*-plain.jar' -exec cp {} /tmp/app.jar \;

FROM eclipse-temurin:21-jre
WORKDIR /app
COPY panelalpha/api.yml /app/config/application-panelalpha.yml
COPY --from=build /tmp/app.jar /app/app.jar
ENV SPRING_PROFILES_ACTIVE=panelalpha
EXPOSE 8080
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=70", "-jar", "/app/app.jar"]

# Web proxy

This is a apache2 config generator for docker containers.

It's based on container labels :

| Label                   | Description                            | Default value | Example                       |
|-------------------------|----------------------------------------|---------------|-------------------------------|
| webproxy.subdomain      | the subdomain to use (app.example.com) | undefined     | `app`                         |
| webproxy.path           | the path to use (example.com/app)      | undefined     | `app`                         |
| webproxy.port           | the internal port to use               | lowest port   | `8080`                        |
| webproxy.serveradmin    | the server admin email                 | undefined     | `test@example.com`            |
| webproxy.websockets     | if the container use websockets        | `false`       | `true`                        |
| webproxy.affinitycookie | to keep user on the same server        | undefined     | `PHPSESSID`                   |
| webproxy.custom         | add custom configuration               | undefined     | `Header set Blabla "blabla"`  |

If no label starting with `webproxy.` is defined, the container will not be proxied.

Also some environment variables can be set and/or put in a `.env` file :

| Environment variable          | Description                                              | Default value | Example                      |
|-------------------------------|----------------------------------------------------------|---------------|------------------------------|
| TOPDOMAIN                     | the top domain to use                                    | `localhost`   | `example.com`                |
| HTTP_PORT                     | the port to listen to http requests                      | `80`          | `8080`                       |
| HTTPS_PORT                    | the port to listen to https requests                     | `443`         | `8443`                       |
| HTDOCS_DIRECTORY              | the directory to serve default static files              | `./htdocs`    | `/var/www/html`              |
| DEFAULT_REDIRECT_TO_TOPDOMAIN | if redirect all unknown subdomains to the top domain     | `false`       | `true`                       |
| REDIRECT_TO_SECURE            | if redirect all http requests to https                   | `false`       | `true`                       |
| IGNORE_PATHS                  | paths to ignore when proxying on top domain              | undefined     | `app,data`                   |
| ACME_EMAIL                    | contact email for certificates, enables HTTPS if set     | undefined     | `test@example.com`           |
| ACME_CA                       | the certificate authority (name or ACME url)             | `LetsEncrypt` | `LetsEncrypt-Test`           |
| CUSTOM_CONFIG                 | add custom configuration to the generated configuration  | undefined     | `Header set Blabla "blabla"` |

## HTTPS

When `ACME_EMAIL` is set, each subdomain gets its own [Let's Encrypt](https://letsencrypt.org/) certificate, requested and renewed automatically by [mod_md](https://httpd.apache.org/docs/2.4/mod/mod_md.html). Setting it means you accept the [terms of service](https://letsencrypt.org/repository/) of the certificate authority.

Port 80 must be reachable from the Internet to validate the domains. A new subdomain answers with a temporary self-signed certificate until its own is ready.

See [docker-gen](https://github.com/nginx-proxy/docker-gen/) for more explanations.

See also [Apache HTTPd documentation](https://httpd.apache.org/docs/2.4/mod/) if you want to add more configuration in [the template](config-generator/templates/apache2.tmpl).
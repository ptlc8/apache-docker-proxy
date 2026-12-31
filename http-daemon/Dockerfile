ARG TAG=2.4-alpine

FROM httpd:${TAG}

# mod_md does not request certificates when it is first loaded by a graceful restart
RUN sed -Ei 's/^#(LoadModule (watchdog|ssl|md)_module)/\1/' /usr/local/apache2/conf/httpd.conf
RUN echo "IncludeOptional web-proxy/*.conf" >> /usr/local/apache2/conf/httpd.conf

COPY ./httpd-reload-on-renewal /usr/local/bin/

CMD ["httpd-reload-on-renewal"]

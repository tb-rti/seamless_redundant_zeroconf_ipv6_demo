FROM docker.io/rticom/connext-base:latest
USER root
COPY rti-routing.service /etc/systemd/system/rti-routing.service
COPY link-local-routes.service /etc/systemd/system/link-local-routes.service
COPY link-local-routes.timer /etc/systemd/system/link-local-routes.timer
RUN mkdir /etc/rti
COPY bridge.xml /etc/rti/bridge.xml
COPY link-local-routes.sh /usr/local/sbin
COPY rti_license.dat /opt/rti.com/rti_connext_dds-7.7.0
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    iputils-ping \
    iproute2 \
    systemd \
    systemd-sysv \
    dbus 
RUN rm -f /lib/systemd/system/multi-user.target.wants/* \
    /etc/systemd/system/*.wants/* \
    /lib/systemd/system/local-fs.target.wants/* \
    /lib/systemd/system/sockets.target.wants/*udev* \
    /lib/systemd/system/sockets.target.wants/*initctl* \
    /lib/systemd/system/sysinit.target.wants/systemd-tmpfiles-setup* \
    /lib/systemd/system/systemd-update-utmp*
STOPSIGNAL SIGRTMIN+3
RUN systemctl enable rti-routing.service
RUN systemctl enable link-local-routes.timer
CMD ["/sbin/init"]

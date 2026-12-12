
**Module:** Linux Administration
**Roadmap Date:** 2026-12-03
**Actual Execution Date:** 2026-12-12
**Host:** LNX01
**Hostname:** `lnx01`
**OS:** Ubuntu 26.04.1 LTS

---

## Objective

Practice Linux service management with `systemd` by:

- Deploying a custom heartbeat service.

- Managing service startup and enablement.

- Verifying service logs through `journalctl`.

- Deploying a scheduled system-health report.

- Managing a `systemd` timer.

- Understanding the difference between a long-running service and a one-shot service.

- Testing a temporary configuration change and restoring the original state.


---

## 1. NorthStar Heartbeat Service

The project-provided heartbeat script was transferred to LNX01 and installed as:

```
/usr/local/bin/northstar-heartbeat.sh
```

The systemd unit was installed as:

```
/etc/systemd/system/northstar-heartbeat.service
```

The script runs continuously and writes a heartbeat message to the system journal every 30 seconds.

The service unit runs the script as the unprivileged `nobody` user.

### Service configuration

```
[Unit]
Description=NorthStar heartbeat logger
After=network.target

[Service]
Type=simple
ExecStart=/usr/local/bin/northstar-heartbeat.sh
Restart=on-failure
RestartSec=5
User=nobody

[Install]
WantedBy=multi-user.target
```

### Service deployment

After installing the files:

```
sudo systemctl daemon-reload
sudo systemctl enable --now northstar-heartbeat
```

The service was verified as:

```
Active: active (running)
Loaded: loaded (...; enabled; preset: enabled)
```

The journal showed heartbeat messages such as:

```
alive load=0.56 host=lnx01
alive load=0.20 host=lnx01
```

### Effective configuration verification

```
systemctl show northstar-heartbeat -p User -p ExecStart -p Restart -p RestartUSec -p ActiveState -p SubState
```

Verified:

```
ActiveState=active
SubState=running
Restart=on-failure
RestartUSec=5s
User=nobody
ExecStart=/usr/local/bin/northstar-heartbeat.sh
```

The process was also verified to run as `nobody`.

### systemd warning

During startup, systemd reported:

```
Special user nobody configured, this is not safe!
```

This was a warning associated with the project-provided `User=nobody` configuration. The service nevertheless started and operated successfully. The supplied project unit was not modified during this task.

---

## 2. Heartbeat Interval Practice

The original heartbeat interval was:

```
sleep 30
```

For the systemd practice exercise, the installed script was temporarily changed to:

```
sleep 10
```

The service was restarted and journal entries confirmed approximately 10-second intervals:

```
06:40:46
06:40:56
06:41:06
06:41:16
```

The interval was then restored to:

```
sleep 30
```

The service was restarted again.

Final verification:

```
active
enabled
sleep 30
```

Therefore the lab was left in its original 30-second configuration.

---

## 3. Daily Health Report

The project-provided health script was installed as:

```
/usr/local/bin/sys-health.sh
```

The systemd service was installed as:

```
/etc/systemd/system/northstar-health.service
```

The timer was installed as:

```
/etc/systemd/system/northstar-health.timer
```

The timer was enabled and started:

```
sudo systemctl daemon-reload
sudo systemctl enable --now northstar-health.timer
```

### Timer configuration

The timer uses:

```
OnCalendar=*-*-* 06:00:00
Persistent=true
```

Therefore the health report is scheduled to run daily at 06:00 UTC.

The timer was verified with:

```
systemctl list-timers --all | grep northstar-health
```

Observed schedule:

```
Sun 2026-12-13 06:00:00 UTC
northstar-health.timer
northstar-health.service
```

The timer was also verified as:

```
enabled
active
```

---

## 4. Manual Health Report Test

The scheduled service was manually triggered rather than waiting for the next scheduled execution:

```
sudo systemctl start northstar-health.service
```

The service completed successfully:

```
code=exited, status=0/SUCCESS
```

Because this is a one-shot health-report service, its final state was:

```
Active: inactive (dead)
```

This is expected. The service performs its task and exits rather than remaining continuously active.

The generated report was written to:

```
/var/log/northstar-health.txt
```

### Report results

The report confirmed:

- Hostname: `lnx01`

- OS: Ubuntu 26.04.1 LTS

- Kernel: `7.0.0-30-generic`

- CPU cores: 2

- Root filesystem usage: 53%

- Failed systemd units: `none`

- Reboot required: `no`

- Pending package updates: 228


The report successfully generated operational information from the system.

---

## 5. Evidence

The following screenshots were captured:

```
evidence/L4/L4-Heartbeat-Service-Active.png
evidence/L4/L4-Health-Timer-Scheduled.png
evidence/L4/L4-Health-Service-Completed.png
```

### Evidence purpose

|Evidence|Purpose|
|---|---|
|`L4-Heartbeat-Service-Active.png`|Proves the heartbeat service is running and enabled|
|`L4-Health-Timer-Scheduled.png`|Proves the health timer is scheduled|
|`L4-Health-Service-Completed.png`|Proves the one-shot health service completed successfully|

No screenshot was taken for the journal output, health report contents, or temporary 10-second interval test because the existing evidence is sufficient.

---

## 6. Key Concepts Learned

### `systemctl enable`

Configures a service to start automatically during the appropriate boot target.

### `systemctl start`

Starts a service immediately without necessarily enabling it for future boots.

### `systemctl enable --now`

Both enables and immediately starts the service.

### `systemctl daemon-reload`

Makes systemd reload unit definitions after adding or changing unit files.

### Long-running service vs one-shot task

`northstar-heartbeat.service` is a long-running service and remains:

```
active (running)
```

`northstar-health.service` performs a task and exits successfully, so after completion it becomes:

```
inactive (dead)
```

That is normal for a one-shot service.

### `systemd timer`

A timer schedules another systemd service for execution. In this lab:

```
northstar-health.timer
        |
northstar-health.service
        |
/usr/local/bin/sys-health.sh
        |
/var/log/northstar-health.txt
```

---

## 7. Final Validation

```
northstar-heartbeat.service
    active
    enabled
    30-second interval
    running as nobody

northstar-health.timer
    active
    enabled
    daily at 06:00 UTC

northstar-health.service
    executed successfully
    status=0/SUCCESS

Health report
    /var/log/northstar-health.txt
    generated successfully
```

**L4 Status: COMPLETE**

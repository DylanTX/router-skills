---
name: quectel-modem-autoconnect-fix
description: Diagnose and fix Quectel cellular modem autoconnect issues on OpenWrt routers causing QMI error 241 (interface-in-use-config-match) when using quectel-CM
---

# Quectel Modem Autoconnect Fix

## Problem Description

When using Quectel modems (RM520N, RM500Q, EC25, etc.) with quectel-CM on OpenWrt, you may encounter:

**Symptoms:**
- quectel-CM fails with `QMUXError = 0xe` and `call_end_reason_verbose = 241`
- Error message: "interface-in-use-config-match"
- Interface wwan0_1 stays DOWN with no IP address
- Modem is registered on network and has carrier IP (via AT+CGPADDR)
- PDP context shows as active (AT+CGACT shows context 1,1)
- AT+CGACT=0 returns ERROR and won't deactivate

**Root Cause:**
The modem has autoconnect enabled (AT+QMAPWAC=1) which establishes an automatic connection on boot with its own parameters. When quectel-CM tries to establish a connection with different configuration, the modem rejects it with error 241 because the interface is already in use.

## Diagnostic Steps

### 1. Check if modem is connected but interface is down

```bash
# Check interface status - will show DOWN/NO IP
ip addr show wwan0_1

# Check if modem has IP from carrier - will show IP address
echo -e "AT+CGPADDR=1\r" > /dev/ttyUSB2
sleep 1
head -5 /dev/ttyUSB2
```

### 2. Check PDP context status

```bash
# Check if PDP context is active - will show 1,1 if autoconnect enabled
echo -e "AT+CGACT?\r" > /dev/ttyUSB2
sleep 1
head -10 /dev/ttyUSB2

# Try to deactivate - will return ERROR if locked by autoconnect
echo -e "AT+CGACT=0,1\r" > /dev/ttyUSB2
sleep 2
head -5 /dev/ttyUSB2
```

### 3. Check quectel-CM logs

```bash
cat /var/run/qmodem/4_1_4_dir/dial_log | grep -E "call_end_reason|QMUXError"

# Look for:
# requestSetupDataCall QMUXResult = 0x1, QMUXError = 0xe
# call_end_reason_verbose is 241
```

### 4. Verify autoconnect is the issue

```bash
# Check autoconnect status
echo -e "AT+QMAPWAC?\r" > /dev/ttyUSB2
sleep 1
head -5 /dev/ttyUSB2

# If output shows +QMAPWAC: 1, autoconnect is ENABLED (this is the problem)
```

## Solution

### Disable Autoconnect

```bash
# 1. Stop quectel-CM
killall quectel-CM-M

# 2. Disable global autoconnect
echo -e "AT+QMAPWAC=0\r" > /dev/ttyUSB2
sleep 1
head -5 /dev/ttyUSB2
# Should see: OK

# 3. Reboot the modem to apply changes
echo -e "AT+CFUN=1,1\r" > /dev/ttyUSB2
# Wait 15-20 seconds for modem to reboot

# 4. Restart qmodem service
/etc/init.d/qmodem_network start

# 5. Wait 10-15 seconds, then verify connection
sleep 12
ip addr show wwan0_1
# Should now show UP with IPv4 and IPv6 addresses

# 6. Test connectivity
ping -c 3 8.8.8.8
```

### Make TTL Bypass Permanent (Optional but Recommended)

Some carriers (like T-Mobile) may detect tethering via TTL values. Add these rules:

```bash
# Set TTL to fixed value to avoid carrier tethering detection
iptables -t mangle -A POSTROUTING -o wwan0_1 -j TTL --ttl-set 64
ip6tables -t mangle -A POSTROUTING -o wwan0_1 -j HL --hl-set 64

# Make permanent by adding to /etc/firewall.user
cat >> /etc/firewall.user << 'EOF'

# TTL bypass for cellular tethering
iptables -t mangle -A POSTROUTING -o wwan0_1 -j TTL --ttl-set 64
ip6tables -t mangle -A POSTROUTING -o wwan0_1 -j HL --hl-set 64
EOF
```

### Verify Autoconnect Stays Disabled

```bash
# After reboot, verify autoconnect is still disabled
echo -e "AT+QMAPWAC?\r" > /dev/ttyUSB2
sleep 1
head -5 /dev/ttyUSB2
# Should show: +QMAPWAC: 0
```

## Alternative: Using MPDN_rule (Advanced)

For more granular control, you can use MPDN_rule configuration:

```bash
# Clear existing MPDN rules
echo -e 'AT+QMAP="MPDN_rule",0\r' > /dev/ttyUSB2
sleep 1

# Set rule without autoconnect (5th parameter = 0)
echo -e 'AT+QMAP="MPDN_rule",0,1,0,0,1\r' > /dev/ttyUSB2
sleep 1

# Verify
echo -e 'AT+QMAP="MPDN_rule"\r' > /dev/ttyUSB2
sleep 1
head -10 /dev/ttyUSB2
```

## Troubleshooting

### Connection still fails after disabling autoconnect

1. Check if modem actually rebooted:
```bash
dmesg | tail -20
# Look for USB re-enumeration messages
```

2. Verify network registration:
```bash
echo -e "AT+COPS?\r" > /dev/ttyUSB2
sleep 1
head -5 /dev/ttyUSB2
# Should show registered on carrier
```

3. Check for other errors in quectel-CM log:
```bash
cat /var/run/qmodem/4_1_4_dir/dial_log | tail -30
```

### Modem won't respond to AT commands

1. Check if AT port is correct:
```bash
ls -l /dev/ttyUSB*
# Usually ttyUSB2 for Quectel modems
```

2. Try different USB port:
```bash
# If /dev/ttyUSB2 doesn't work, try ttyUSB0 or ttyUSB1
```

3. Reset modem via USB:
```bash
echo 0 > /sys/bus/usb/devices/4-1.4/authorized
sleep 2
echo 1 > /sys/bus/usb/devices/4-1.4/authorized
sleep 5
```

## References

- [Quectel Forums: RM520N interface-in-use error](https://forums.quectel.com/t/quecetel-rm520n-eu-unable-to-start-network-qmi-error-14-callfailed-with-interface-in-use-config-match/47857)
- [Quectel RM520N AT Commands Manual](https://files.waveshare.com/upload/8/8a/Quectel_RG520N&RG52xF&RG530F&RM520N&RM530N_Series_AT_Commands_Manual_V1.0.0_Preliminary_20220812.pdf)
- [QMI Error Codes Reference](https://github.com/abferm/libqmi/blob/master/src/libqmi-glib/qmi-enums-wds.h)

## Supported Modems

This solution works for:
- Quectel RM520N-GL (tested)
- Quectel RM500Q
- Quectel EC25
- Quectel EC20
- Other Quectel modems supporting AT+QMAPWAC command

## When to Use This Skill

Use this skill when:
- User reports quectel-CM connection failures on OpenWrt
- Error logs show QMUXError 0xe with verbose reason 241
- Modem is registered but interface won't come up
- AT+CGACT shows active context but quectel-CM can't connect
- Error message mentions "interface-in-use" or "config-match"

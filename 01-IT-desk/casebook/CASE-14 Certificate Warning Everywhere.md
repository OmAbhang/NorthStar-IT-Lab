# CASE-14: Certificate warnings everywhere

- **Date:** 2026-11-09
    
- **GLPI ticket number:** #10
    
- **Environment:** CL01 (Windows 11, domain-joined to `northstar.lab`)
    
- **S1-8 status:** Previously reproduced/investigated during S1-6; no duplicate time-change fault injection performed.
    

## How to create the problem (safe, in your lab)

A certificate-warning scenario can be reproduced safely by using a deliberately expired HTTPS test site such as `expired.badssl.com`.

The original S1-6 investigation used this controlled test instead of changing the system clock.

The S1-8 template procedure of disabling automatic time synchronization and setting the date two years in the past was **not repeated**, because the certificate-warning behavior had already been technically demonstrated.

## Symptom (user's words)

> I get a red warning on every website about my certificate.

## Impact / urgency / priority

- **Impact:** Low
    
- **Urgency:** Medium
    
- **GLPI calculated priority:** Medium / P3
    
- **Suggested priority from scenario:** P4
    

GLPI calculated the final priority from the configured Impact/Urgency rules.

## Tools to use

- Windows Settings → Time & language → Date & time
    
- `w32tm /query /status`
    
- `w32tm /resync`
    
- Browser HTTPS test site
    
- `ping`
    
- `nslookup`
    

Certificate validation depends partly on correct system time. HTTPS certificates have validity periods (`Not Before` and `Not After`). If a system clock is significantly wrong, a certificate that is currently valid can appear to be expired or not yet valid.

## Diagnosis steps

|Step|Command or action|What it told me|
|---|---|---|
|1|Checked CL01 network connectivity and DNS|The workstation had working connectivity and DNS during the certificate investigation.|
|2|Opened normal HTTPS websites such as Google and Microsoft|Normal HTTPS sites loaded successfully, showing the issue was not a universal HTTPS failure.|
|3|Opened `https://expired.badssl.com`|The browser correctly displayed a certificate warning for the deliberately expired test certificate.|
|4|Checked Windows date/time and synchronization status|System time and Windows Time synchronization were healthy; the system was using DC01 as the time source.|
|5|`w32tm /query /status`|Confirmed Windows Time synchronization information and the configured time source.|
|6|Compared the controlled certificate-warning result with normal websites|The warning was associated with the intentionally invalid certificate rather than a general browser or HTTPS failure.|

## Root cause

The certificate warning was demonstrated using a deliberately expired test certificate.

The investigation did **not** establish a real certificate problem affecting normal production websites. Normal HTTPS sites loaded successfully and the Windows system clock/time synchronization was healthy.

Therefore, the controlled root cause for the lab reproduction was:

**The test website presented an expired TLS certificate, which correctly caused the browser to display a certificate warning.**

Incorrect system time is also a valid real-world cause of certificate errors because certificate validity is checked against the client's system clock, but an incorrect-clock condition was **not used as the demonstrated root cause in this run**.

## Fix

No production certificate repair was required.

For the controlled test, the correct action was to recognize that the certificate presented by the test site was intentionally expired.

For a genuine workstation certificate warning, the first remediation steps would be:

1. Verify the workstation's date and time.
    
2. Verify the Windows Time service and domain time synchronization.
    
3. Run `w32tm /resync` when appropriate.
    
4. Verify DNS and network connectivity.
    
5. Check whether the certificate is expired, not-yet-valid, issued to the wrong hostname, or otherwise untrusted.
    

## Verification

- Normal HTTPS websites loaded successfully.
    
- The intentionally expired test certificate produced the expected browser warning.
    
- Windows time synchronization remained healthy.
    
- CL01 was restored to its known-good state after the investigation.
    

**Result: PASS — certificate-warning behavior successfully demonstrated with a controlled expired certificate.**

## KB article to link

**KB-CERT-001 — Troubleshooting HTTPS Certificate Warnings**

Recommended contents:

- Check system date/time.
    
- Verify domain time synchronization.
    
- Run `w32tm /resync`.
    
- Check DNS.
    
- Inspect certificate validity dates.
    
- Check certificate hostname.
    
- Check certificate trust chain.
    
- Never bypass certificate warnings blindly on unknown websites.
    

## Time taken / what I learned

The case demonstrated that a browser certificate warning does not automatically mean the workstation or network is broken.

I learned to distinguish between:

- an actually invalid/expired certificate,
    
- incorrect client system time,
    
- DNS/network problems,
    
- hostname mismatch,
    
- and certificate trust-chain problems.
    

The most important lesson is to **verify the certificate and system time before treating every HTTPS warning as a browser or network failure**.
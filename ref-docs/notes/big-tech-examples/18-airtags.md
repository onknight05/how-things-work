# 18. How Apple AirTags Work

**Source:** [How Do AirTags Work](https://newsletter.systemdesign.one/p/how-do-airtags-work) - Neo Kim, #64, Jan 2025
**Coverage:** Free preview. Cuts off at section 3, "Finding AirTag's Location". Filled in below from the **System Design Playbook** PDF (page 13), which covers the same material end to end.

## The constraint

An AirTag has a low-power CPU and a tiny amount of memory. A tracking device must report accurate location regularly, but GPS, WiFi, and cellular all consume power, and maintaining GPS hardware is expensive.

So the AirTag has **no GPS, no WiFi, no cellular**. It uses **Bluetooth Low Energy** only.

The insight the whole design hangs on: **the AirTag never knows where it is, and never sends a location.** It broadcasts an identity. Other people's phones supply the location.

## 1. Setup: the key pair

When a user adds an AirTag, a **public-private key pair** is generated using **elliptic curve cryptography**, shared between the AirTag and the user's account.

- Location data is **encrypted with the public key**
- Only the user's account can decrypt it, with the **private key**

The article's analogy: the public key is an email address (anyone can send to it); the private key is the inbox password (only you can read). Authenticity is verified via digital signature, like checking the sender's address.

This is what makes the crowd-sourced network privacy-preserving. Apple's servers relay encrypted blobs they cannot read.

## 2. Broadcasting location

### When the owner's iPhone is nearby

Location is sent over **Bluetooth** or **Ultra Wideband** (a wireless technology for high-speed, short-range communication) for precision and efficiency. UWB is what enables Precision Finding with directional arrows.

### When the owner's iPhone is far away

This is the interesting case. It relies on **someone else's iPhone**:

1. The AirTag **broadcasts its public key every 2 seconds over BLE**
2. A nearby stranger's iPhone receives the broadcast
3. **That iPhone encrypts its own location and a timestamp using the received public key**
4. That iPhone uploads the encrypted blob to Apple's servers over HTTP(S)

> Put simply, AirTag doesn't send location data; instead, only the public key. The iPhone then includes its location data and encrypts it.

The finder's iPhone learns nothing about the AirTag's owner. Apple learns nothing about the location. Only the owner can decrypt.

## 3. Finding the AirTag's location (from the playbook, since the article paywalls this)

The owner **decrypts the received location data using the private key**.

The playbook's ten-point summary of the whole system:

1. An AirTag contains a low-power CPU and a tiny amount of memory
2. A public-private key pair is created when a user adds an AirTag
3. No GPS, WiFi, or cellular; Bluetooth Low Energy instead
4. Location near the owner's iPhone is sent via Bluetooth or Ultra Wideband
5. But those fail when the owner's iPhone is far away
6. So the AirTag broadcasts its public key every 2 seconds over Bluetooth
7. A nearby stranger's iPhone receives the broadcast
8. That iPhone encrypts its location and timestamp with the received public key
9. That iPhone uploads the encrypted data to Apple's server over HTTPS
10. The owner decrypts the received location with the private key

## Takeaways

1. **Invert the problem.** The device that needs locating is the one least able to determine its location. Making every other iPhone the sensor turns a hardware constraint into a network effect.
2. Asymmetric crypto is what makes crowd-sourcing acceptable. The relay network (both the finder's phone and Apple's servers) handles data it cannot read. Privacy is enforced by mathematics, not policy.
3. The power budget drove every decision: no GPS, BLE only, a 2-second broadcast interval, and no receive-and-process work on the tag at all.
4. Ultra Wideband is the short-range precision layer; BLE is the long-range discovery layer. Two radios, two jobs.
5. A single-purpose device with a hundred million relays is more capable than the same device with GPS. The system, not the hardware, is the product.

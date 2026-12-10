<img width="1000"  alt="fabric generator banner 1 20 1" src="https://github.com/user-attachments/assets/2ecedb22-f32b-44cd-8337-37299cf81899" />

# Fabric 1.20.1 Generator 

**Status: MCreator 2026.3 release baseline.** The generator targets MCreator 2026.3 and Minecraft Fabric 1.20.1.

## What this is

A Fabric 1.20.1 generator plugin for MCreator, built on the lineage of [Goldorion's Fabric 1.20.1 Generator](https://github.com/Goldorion/Fabric-Generator-MCreator). Goldorion's generator is solid and stable to work with, but it has remained on older MCreator versions. This project continues that journey.

## Current goal

The current goal is to keep the generator usable on **MCreator 2026.3** and to restore the features that were previously missing:

- Keep the existing generator's functionality running on **MCreator 2026.3**.
- Embed the `datapack-1.20.1` and `forge-1.20.1` base layers so the plugin does not depend on MCreator's bundled 1.20.1 generators.
- Port the 2026.3 generator model (`base_types`, `types.base_*`) and then add the 2026.3 features and the previously missing triggers.

## DSH Empowers Accelerated Plugin Development

<img width="1000" alt="dsh" src="https://github.com/user-attachments/assets/1b0b22c9-5213-48eb-9e51-6de70e852dec" />

This project includes code generated with **DSH (AI)** assistance.

## Who this is for — and who it is not for

This is for people who still work with **Fabric 1.20.1** and want to stay on a newer MCreator workflow. It is **not** an official continuation of Goldorion's plugin, and it does not target newer Minecraft versions. 

## Important

- This project is **not officially supported** by Goldorion, Fabric, or MCreator. Do not expect official support from their communities.

## Compatibility

- MCreator 2026.3 (`2026003`)
- Minecraft 1.20.1
- Fabric Loader 0.20.1
- Fabric API 0.92.12+1.20.1
- Generated projects target Java 17

## Installation

Build the plugin ZIP, then place `generator-fabric-1.20.1.zip` in the MCreator plugins directory and restart MCreator. The ZIP contains only runtime generator files.

## Building

The plugin project requires Java 25 and uses the checked-in Gradle 9.9.3 wrapper:

```powershell
.\gradlew.bat build
```

The build output is `build/libs/generator-fabric-1.20.1.zip`. The build does not copy the ZIP into MCreator.

## Network and repositories

Generated Fabric workspaces default to `mcreator.mavenMirror=auto`, which probes the official Maven hosts and falls back to reachable regional mirrors. Set `official`, `cn`, or `ru` with `-Pmcreator.mavenMirror=...` when a fixed profile is needed. The workspace wrapper uses the public Gradle 9.9.3 distribution URL.

## Source

https://github.com/litQA/Fabric-1.20.1-Generator

## License

This project is licensed under **CC BY-NC 4.0**.

# MCreator - Minecraft Mod Maker

[![MCreator](https://mcreator.net/image/brand/mcreator300s.png)](https://mcreator.net/)

MCreator is an open-source software used to make Minecraft Java Edition mods, Minecraft Bedrock Edition Add-Ons, resource packs, and data packs using an intuitive easy-to-learn interface or with an integrated code editor. It is used worldwide by Minecraft players, aspiring mod developers, for education, online classes, and STEM workshops. 

NOT AN OFFICIAL MINECRAFT PRODUCT. NOT APPROVED BY OR ASSOCIATED WITH MOJANG OR MICROSOFT.

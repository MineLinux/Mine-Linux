# Minecraft Usage and Intellectual-Property Compliance

**Status:** Planning policy; approved as a MineLinux engineering requirement.  
**Applies to:** MineLinux OS, Mine Desktop, first-party applications, ISO images, repositories, websites, documentation, screenshots, videos, community services, marketplace listings and promotional materials.  
**Last reviewed:** 2026-12-28  
**Legal status:** Engineering guidance, not legal advice or a legal determination that any proposed use is permitted.

## 1. Purpose

MineLinux should respect the intellectual-property rights and published usage rules of Mojang Studios and Microsoft. Minecraft may inform the project's broad design inspiration, but MineLinux must establish an independent identity and must not imply that it is official, approved, endorsed by, sponsored by, affiliated with or supported by Mojang or Microsoft.

This document translates the Minecraft Usage Guidelines supplied for project planning into practical development and release controls. It is an original summary, not a reproduction of the guidelines.

## 2. Authoritative source and review duty

The official Minecraft Usage Guidelines are published by Mojang/Microsoft:

- https://www.minecraft.net/en-us/usage-guidelines

The guidelines, Minecraft EULA, Microsoft Service Agreement, privacy terms and applicable laws may change. Before each public release and material branding or marketing change, the project owner must review the then-current official terms. Record the review date and any resulting decisions in the project legal/compliance records.

If the official page moves, locate the current official Mojang/Minecraft usage-guidelines page rather than relying on a copied third-party version.

## 3. Scope and interpretation

The published guidelines describe permissions and limits for Minecraft players and fans. They expressly distinguish that audience from commercial companies, corporate brands, advertising agencies, non-profits, political organizations and governments using Minecraft to promote unrelated products, services or agendas.

MineLinux is an independent software and operating-system project that intends to distribute software publicly. We must **not assume that fan-community allowances automatically authorize MineLinux's branding, product design, distribution, advertising or commercial activity**. Whether a particular activity is commercial or otherwise permitted is a legal question; obtain qualified advice or written permission where needed.

The guidelines do not transfer ownership of Minecraft intellectual property. Rights in Minecraft names, brands, assets and derivatives remain with their respective owners, and permissions described in the guidelines may be changed or withdrawn.

## 4. Mandatory MineLinux rules

### 4.1 Independent identity and no implied affiliation

- Do not use Minecraft, Mojang or Microsoft logos, wordmarks, official product marks or confusingly similar branding as MineLinux product identity.
- Do not name MineLinux, Mine Desktop, an application, a repository, a website, an event or a service in a way likely to imply official Minecraft status or affiliation.
- Do not use official Minecraft typography, distinctive logo styling, official brand compositions or other protected brand elements in MineLinux logos or product branding.
- Do not claim endorsement, partnership, sponsorship, authorization or compatibility certification unless documented written permission supports the exact claim.
- Keep MineLinux product names, logos, iconography, website design and promotional identity original.
- Complete trademark clearance for MineLinux, Mine Desktop and first-party application names before filing, launch or substantial promotion. Search relevant jurisdictions and confusingly similar marks; obtain qualified trademark advice.

### 4.2 Game names and descriptive references

- Minecraft must never be the primary or dominant name of a MineLinux product, service, publication, event or project.
- Do not use Minecraft as a search keyword, tag or metadata bait for unrelated or counterfeit offerings.
- Any descriptive reference to Minecraft must be necessary, accurate, limited, secondary and non-prominent, and must not use Minecraft brand artwork or styling.
- Because the published guidelines limit their audience and permissions, do not treat the descriptive-reference allowance as blanket authorization for MineLinux's commercial or organizational activities. Seek legal review before using Minecraft in public-facing product descriptions, advertising or promotions.

### 4.3 Assets, textures, audio, code and game files

Unless a separate written licence or permission clearly authorizes the exact use:

- Do not package, redistribute, mirror, modify or extract Minecraft game code, binaries, game files, assets or modified game distributions.
- Do not include official Minecraft textures, screenshots, artwork, models, skins, fonts, music, sound effects or other audio in MineLinux, Mine Desktop, application packages, themes, wallpapers, websites, documentation or release media.
- Do not copy or lightly alter official assets and present them as original MineLinux artwork.
- Do not assume that attribution, a disclaimer, non-profit status, free distribution or a link to the original source makes an otherwise unauthorized use permissible.
- Do not use Minecraft gameplay or assets to promote MineLinux or unrelated products without the required written authorization and legal review.

### 4.4 Original Minecraft-inspired design

The project may explore broad, independently expressed design ideas such as pixel-art interfaces, inventory metaphors, block-like geometry, hotbar-like application navigation, achievement-style notifications and panoramic landscapes, provided the implementation is genuinely original and does not copy protected expression, distinctive branding or confusing trade dress.

A close recreation of an official texture, interface artwork, sound, font, screenshot or other distinctive asset is not made safe merely by redrawing it. When similarity is uncertain, replace it with a clearly distinct design or obtain legal review and written permission.

**Existing blueprint dependency requiring resolution:** The current product blueprint refers to the authentic Minecraft Java Edition hotbar texture and Minecraft panorama wallpaper. These must be treated as **blocked for redistribution and public release** unless MineLinux obtains documented permission or a licence covering the exact assets and distribution. The preferred fallback is original MineLinux artwork and an independently designed application bar and panorama. Do not silently bundle extracted game assets.

### 4.5 Launchers and access to the game

- MineLinux may provide integration with independently obtained, legitimate Minecraft installations only where the relevant launcher, account, distribution and usage terms permit it.
- Do not bundle Minecraft itself, modified game files, unauthorized copies or launchers configured to bypass authentication, ownership checks or access controls.
- Do not promote cracked launchers, piracy, account sharing or methods to obtain paid game content without authorization.
- Clearly separate MineLinux software from third-party launchers and disclose their publisher, source, licence and support contact.
- Recheck current Minecraft EULA and launcher terms before implementing or advertising launcher integrations.

### 4.6 Website, community, events and promotion

- Keep MineLinux websites, forums, Discord communities, events, advertisements, videos and release announcements independently branded.
- Do not use Minecraft gameplay, official assets or Minecraft branding as a promotional vehicle for MineLinux or unrelated products without prior written authorization where required.
- Do not use official Minecraft artwork or logos in event posters, merchandise, social media banners, thumbnails or advertising.
- Do not imply that Mojang or Microsoft operates, moderates, sponsors or supports MineLinux community services.
- Identify MineLinux as the publisher/operator and provide genuine project contact details for products and services.
- Any use of Minecraft references in community content, events, streams or screenshots must be reviewed against the current official guidelines and applicable third-party rights.

### 4.7 Disclaimers

The project README already states that MineLinux is independent and is not affiliated with, endorsed by or sponsored by Mojang Studios or Microsoft. Preserve this notice where appropriate.

A disclaimer is a transparency measure only. It does **not** grant permission, cure trademark confusion, authorize copying, or replace a licence or written consent. If a proposed use requires a specific disclaimer under the current official guidelines, legal review must confirm the wording, placement and scope before publication.

## 5. Asset provenance and third-party compliance

Every non-trivial asset shipped or published by MineLinux must have a traceable record containing, as applicable:

- Asset name and description.
- Creator or rights holder.
- Original source URL or repository.
- Exact licence or written permission.
- Required attribution and notice text.
- Modification history.
- Redistribution, commercial-use and sublicensing conditions.
- Product/package/release locations where the asset is used.
- Reviewer and review date.

Apply this process to icons, fonts, wallpapers, sounds, music, screenshots, illustrations, templates, code, libraries and documentation. If provenance or redistribution rights cannot be established, do not ship the asset.

Maintain a third-party notices file and a machine-readable software bill of materials (SBOM) for releases. Review the actual licence of each Qt module and dependency rather than assuming all components share one licence.

## 6. Release gates

A public ISO, Mine Desktop release, website launch or promotional campaign must not pass its legal/IP review unless all applicable checks below are complete:

- [ ] No unlicensed Minecraft game code, binaries, files or assets are included.
- [ ] No unlicensed official textures, hotbar artwork, panorama, fonts, sounds, music, models or screenshots are included.
- [ ] All shipped assets have documented provenance and redistribution rights.
- [ ] Product names, logos, UI branding and promotional materials are independently branded.
- [ ] No content implies Mojang/Microsoft affiliation, endorsement or approval.
- [ ] Any Minecraft reference has been reviewed for necessity, prominence, context and current policy.
- [ ] Launcher integration does not bypass legitimate ownership, authentication or access restrictions.
- [ ] Third-party licences, notices, attribution and SBOM are complete.
- [ ] Website, community and event materials have been reviewed.
- [ ] Current official guidelines and applicable terms have been checked.
- [ ] Uncertain or high-risk uses have written permission or documented review by qualified IP counsel.

A failed or uncertain check is a release blocker for the affected content. Remove or replace the content until the rights position is resolved.

## 7. Ownership, permissions and escalation

- MineLinux contributors must submit only work they created or are authorized to contribute and must disclose third-party sources.
- Do not accept assets with unclear ownership, copied Minecraft artwork or incompatible licences.
- Preserve written permissions and licences in the project records.
- Escalate trademark conflicts, takedown notices, rights-holder inquiries, uncertain derivative-work questions and proposed uses of official Minecraft assets to the project owner and qualified IP counsel.
- Do not respond to legal notices by making admissions or promises without appropriate review.
- Do not assume that a permission described in a guideline is irrevocable; record any conditions and expiry or revocation terms.

## 8. Related project documents

This policy must be read alongside:

- `PROJECT_BLUEPRINT.md`
- `README.md`
- `BRANCH_POLICY.md`
- The project licence and contributor terms
- Third-party attribution and asset-licensing records, once established
- The current Minecraft Usage Guidelines, EULA and other applicable official terms

## 9. Important notice

This document is an internal engineering and project-governance policy. It is not legal advice, does not reproduce or replace Mojang/Microsoft's legal terms, and does not guarantee that any design or use is lawful. Obtain advice from a qualified intellectual-property lawyer for material commercial, trademark, copyright, licensing or international-distribution decisions.

**Project principle:** Be inspired by broad creative ideas; create our own expression; use only assets we have the right to distribute; never imply affiliation; and resolve legal uncertainty before release.

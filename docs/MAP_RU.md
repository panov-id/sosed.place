# Карта проекта sosed.place — сгенерирована project-map.py, руками не править

Пересобрать: `/project-map` или `~/.claude/scripts/bin/project-map.py`.

## Папки: какая ссылается на какую

```mermaid
flowchart LR
  design[design] --> _корень_[(корень)]
  design[design] --> landing[landing]
  docs[docs] --> _корень_[(корень)]
  docs[docs] --> deploy[deploy]
  docs[docs] --> design[design]
  docs[docs] --> landing[landing]
  landing[landing] --> docs[docs]
  legal[legal] --> landing[landing]
```

## Документ → на что ссылается · кто ссылается на него

- `README.md` → —  ·  ← —
- `README_RU.md` → —  ·  ← —
- `TRADEMARK_EN.md` → —  ·  ← —
- `TRADEMARK_RU.md` → —  ·  ← —
- `design/DESIGN_SPEC_EN.md` → design/DESIGN_SPEC_RU.md, design/compress-images.py, design/sosed-landing.template.html  ·  ← design/DESIGN_SPEC_RU.md, design/interface/README_EN.md
- `design/DESIGN_SPEC_RU.md` → design/DESIGN_SPEC_EN.md, design/compress-images.py, design/sosed-landing.template.html  ·  ← design/DESIGN_SPEC_EN.md, design/interface/README_RU.md
- `design/interface/README_EN.md` → design/DESIGN_SPEC_EN.md, design/interface/03-feed-shape.svg, design/interface/03-feed.svg, design/interface/17-stickers.svg, design/interface/foundations.svg, design/interface/render.py, docs, landing/fonts.css, landing/index.html  ·  ← —
- `design/interface/README_RU.md` → design/DESIGN_SPEC_RU.md, design/interface/03-feed-shape.svg, design/interface/03-feed.svg, design/interface/17-stickers.svg, design/interface/foundations.svg, design/interface/render.py, docs, landing/fonts.css, landing/index.html  ·  ← —
- `docs/00-mechanics_EN.md` → design/interface, docs, docs/02-name-screen_EN.md, docs/07-chat-list_EN.md, docs/13-devices_EN.md, docs/26-place-qr_EN.md, landing/legal/privacy_EN.md  ·  ← docs/01-splash-screen_EN.md, docs/02-name-screen_EN.md, docs/03-feed-screen_EN.md, docs/04-post-composer_EN.md, docs/05-message-actions_EN.md, docs/06-match-and-chat_EN.md, docs/07-chat-list_EN.md, docs/08-chat-screen_EN.md, docs/09-my-messages_EN.md, docs/10-settings-screen_EN.md, docs/11-empty-and-edge-states_EN.md, docs/12-identity-and-security_EN.md, docs/13-devices_EN.md, docs/14-support_EN.md, docs/17-offer_EN.md, docs/19-table_EN.md, docs/20-step-away_EN.md, docs/21-console_EN.md, docs/22-appearance_EN.md, docs/23-phrase-viewer_EN.md, docs/24-hints_EN.md, docs/25-my-likes_EN.md, docs/26-place-qr_EN.md
- `docs/00-mechanics_RU.md` → design/interface, docs, docs/02-name-screen_RU.md, docs/07-chat-list_RU.md, docs/13-devices_RU.md, docs/26-place-qr_RU.md, landing/legal/privacy_EN.md  ·  ← docs/01-splash-screen_RU.md, docs/02-name-screen_RU.md, docs/03-feed-screen_RU.md, docs/04-post-composer_RU.md, docs/05-message-actions_RU.md, docs/06-match-and-chat_RU.md, docs/07-chat-list_RU.md, docs/08-chat-screen_RU.md, docs/09-my-messages_RU.md, docs/10-settings-screen_RU.md, docs/11-empty-and-edge-states_RU.md, docs/12-identity-and-security_RU.md, docs/13-devices_RU.md, docs/14-support_RU.md, docs/17-offer_RU.md, docs/19-table_RU.md, docs/20-step-away_RU.md, docs/21-console_RU.md, docs/22-appearance_RU.md, docs/23-phrase-viewer_RU.md, docs/24-hints_RU.md, docs/25-my-likes_RU.md, docs/26-place-qr_RU.md
- `docs/01-splash-screen_EN.md` → docs/00-mechanics_EN.md, docs/02-name-screen_EN.md  ·  ← landing/SPEC_EN.md
- `docs/01-splash-screen_RU.md` → docs/00-mechanics_RU.md, docs/02-name-screen_RU.md  ·  ← landing/SPEC_RU.md
- `docs/02-name-screen_EN.md` → docs/00-mechanics_EN.md, docs/03-feed-screen_EN.md, docs/11-empty-and-edge-states_EN.md  ·  ← docs/00-mechanics_EN.md, docs/01-splash-screen_EN.md, docs/26-place-qr_EN.md
- `docs/02-name-screen_RU.md` → docs/00-mechanics_RU.md, docs/03-feed-screen_RU.md, docs/11-empty-and-edge-states_RU.md  ·  ← docs/00-mechanics_RU.md, docs/01-splash-screen_RU.md, docs/26-place-qr_RU.md
- `docs/03-feed-screen_EN.md` → docs/00-mechanics_EN.md, docs/11-empty-and-edge-states_EN.md  ·  ← docs/02-name-screen_EN.md
- `docs/03-feed-screen_RU.md` → docs/00-mechanics_RU.md, docs/11-empty-and-edge-states_RU.md  ·  ← docs/02-name-screen_RU.md
- `docs/04-post-composer_EN.md` → docs/00-mechanics_EN.md, docs/11-empty-and-edge-states_EN.md  ·  ← —
- `docs/04-post-composer_RU.md` → docs/00-mechanics_RU.md, docs/11-empty-and-edge-states_RU.md  ·  ← —
- `docs/05-message-actions_EN.md` → docs/00-mechanics_EN.md, docs/11-empty-and-edge-states_EN.md  ·  ← —
- `docs/05-message-actions_RU.md` → docs/00-mechanics_RU.md, docs/11-empty-and-edge-states_RU.md  ·  ← —
- `docs/06-match-and-chat_EN.md` → docs/00-mechanics_EN.md, docs/07-chat-list_EN.md, docs/08-chat-screen_EN.md, docs/11-empty-and-edge-states_EN.md  ·  ← —
- `docs/06-match-and-chat_RU.md` → docs/00-mechanics_RU.md, docs/07-chat-list_RU.md, docs/08-chat-screen_RU.md, docs/11-empty-and-edge-states_RU.md  ·  ← —
- `docs/07-chat-list_EN.md` → docs/00-mechanics_EN.md, docs/11-empty-and-edge-states_EN.md  ·  ← docs/00-mechanics_EN.md, docs/06-match-and-chat_EN.md
- `docs/07-chat-list_RU.md` → docs/00-mechanics_RU.md, docs/11-empty-and-edge-states_RU.md  ·  ← docs/00-mechanics_RU.md, docs/06-match-and-chat_RU.md
- `docs/08-chat-screen_EN.md` → docs/00-mechanics_EN.md, docs/11-empty-and-edge-states_EN.md  ·  ← docs/06-match-and-chat_EN.md
- `docs/08-chat-screen_RU.md` → docs/00-mechanics_RU.md, docs/11-empty-and-edge-states_RU.md  ·  ← docs/06-match-and-chat_RU.md
- `docs/09-my-messages_EN.md` → docs/00-mechanics_EN.md, docs/11-empty-and-edge-states_EN.md  ·  ← —
- `docs/09-my-messages_RU.md` → docs/00-mechanics_RU.md, docs/11-empty-and-edge-states_RU.md  ·  ← —
- `docs/10-settings-screen_EN.md` → docs/00-mechanics_EN.md, docs/11-empty-and-edge-states_EN.md  ·  ← —
- `docs/10-settings-screen_RU.md` → docs/00-mechanics_RU.md, docs/11-empty-and-edge-states_RU.md  ·  ← —
- `docs/11-empty-and-edge-states_EN.md` → docs/00-mechanics_EN.md  ·  ← docs/02-name-screen_EN.md, docs/03-feed-screen_EN.md, docs/04-post-composer_EN.md, docs/05-message-actions_EN.md, docs/06-match-and-chat_EN.md, docs/07-chat-list_EN.md, docs/08-chat-screen_EN.md, docs/09-my-messages_EN.md, docs/10-settings-screen_EN.md, docs/12-identity-and-security_EN.md, docs/14-support_EN.md, docs/17-offer_EN.md, docs/18-game-in-chat_EN.md, docs/19-table_EN.md, docs/20-step-away_EN.md, docs/22-appearance_EN.md, docs/23-phrase-viewer_EN.md, docs/24-hints_EN.md, docs/25-my-likes_EN.md
- `docs/11-empty-and-edge-states_RU.md` → docs/00-mechanics_RU.md  ·  ← docs/02-name-screen_RU.md, docs/03-feed-screen_RU.md, docs/04-post-composer_RU.md, docs/05-message-actions_RU.md, docs/06-match-and-chat_RU.md, docs/07-chat-list_RU.md, docs/08-chat-screen_RU.md, docs/09-my-messages_RU.md, docs/10-settings-screen_RU.md, docs/12-identity-and-security_RU.md, docs/14-support_RU.md, docs/17-offer_RU.md, docs/18-game-in-chat_RU.md, docs/19-table_RU.md, docs/20-step-away_RU.md, docs/22-appearance_RU.md, docs/23-phrase-viewer_RU.md, docs/24-hints_RU.md, docs/25-my-likes_RU.md
- `docs/12-identity-and-security_EN.md` → docs/00-mechanics_EN.md, docs/11-empty-and-edge-states_EN.md  ·  ← —
- `docs/12-identity-and-security_RU.md` → docs/00-mechanics_RU.md, docs/11-empty-and-edge-states_RU.md  ·  ← —
- `docs/13-devices_EN.md` → docs/00-mechanics_EN.md  ·  ← docs/00-mechanics_EN.md
- `docs/13-devices_RU.md` → docs/00-mechanics_RU.md  ·  ← docs/00-mechanics_RU.md
- `docs/14-support_EN.md` → docs/00-mechanics_EN.md, docs/11-empty-and-edge-states_EN.md  ·  ← —
- `docs/14-support_RU.md` → docs/00-mechanics_RU.md, docs/11-empty-and-edge-states_RU.md  ·  ← —
- `docs/15-legal-documents_EN.md` → deploy/legal-revisions.json  ·  ← —
- `docs/15-legal-documents_RU.md` → deploy/legal-revisions.json  ·  ← —
- `docs/16-stickers_EN.md` → —  ·  ← —
- `docs/16-stickers_RU.md` → —  ·  ← —
- `docs/17-offer_EN.md` → docs/00-mechanics_EN.md, docs/11-empty-and-edge-states_EN.md  ·  ← —
- `docs/17-offer_RU.md` → docs/00-mechanics_RU.md, docs/11-empty-and-edge-states_RU.md  ·  ← —
- `docs/18-game-in-chat_EN.md` → docs/11-empty-and-edge-states_EN.md  ·  ← —
- `docs/18-game-in-chat_RU.md` → docs/11-empty-and-edge-states_RU.md  ·  ← —
- `docs/19-table_EN.md` → docs/00-mechanics_EN.md, docs/11-empty-and-edge-states_EN.md  ·  ← docs/26-place-qr_EN.md
- `docs/19-table_RU.md` → docs/00-mechanics_RU.md, docs/11-empty-and-edge-states_RU.md  ·  ← docs/26-place-qr_RU.md
- `docs/20-step-away_EN.md` → docs/00-mechanics_EN.md, docs/11-empty-and-edge-states_EN.md  ·  ← —
- `docs/20-step-away_RU.md` → docs/00-mechanics_RU.md, docs/11-empty-and-edge-states_RU.md  ·  ← —
- `docs/21-console_EN.md` → docs/00-mechanics_EN.md  ·  ← —
- `docs/21-console_RU.md` → docs/00-mechanics_RU.md  ·  ← —
- `docs/22-appearance_EN.md` → docs/00-mechanics_EN.md, docs/11-empty-and-edge-states_EN.md  ·  ← —
- `docs/22-appearance_RU.md` → docs/00-mechanics_RU.md, docs/11-empty-and-edge-states_RU.md  ·  ← —
- `docs/23-phrase-viewer_EN.md` → docs/00-mechanics_EN.md, docs/11-empty-and-edge-states_EN.md  ·  ← —
- `docs/23-phrase-viewer_RU.md` → docs/00-mechanics_RU.md, docs/11-empty-and-edge-states_RU.md  ·  ← —
- `docs/24-hints_EN.md` → docs/00-mechanics_EN.md, docs/11-empty-and-edge-states_EN.md  ·  ← —
- `docs/24-hints_RU.md` → docs/00-mechanics_RU.md, docs/11-empty-and-edge-states_RU.md  ·  ← —
- `docs/25-my-likes_EN.md` → docs/00-mechanics_EN.md, docs/11-empty-and-edge-states_EN.md  ·  ← —
- `docs/25-my-likes_RU.md` → docs/00-mechanics_RU.md, docs/11-empty-and-edge-states_RU.md  ·  ← —
- `docs/26-place-qr_EN.md` → docs/00-mechanics_EN.md, docs/02-name-screen_EN.md, docs/19-table_EN.md  ·  ← docs/00-mechanics_EN.md
- `docs/26-place-qr_RU.md` → docs/00-mechanics_RU.md, docs/02-name-screen_RU.md, docs/19-table_RU.md  ·  ← docs/00-mechanics_RU.md
- `docs/SEO_AND_ANALYTICS_EN.md` → —  ·  ← —
- `docs/SEO_AND_ANALYTICS_RU.md` → —  ·  ← —
- `landing/SPEC_EN.md` → docs/01-splash-screen_EN.md  ·  ← —
- `landing/SPEC_RU.md` → docs/01-splash-screen_RU.md  ·  ← —
- `landing/legal/changes_EN.md` → —  ·  ← —
- `landing/legal/community-guidelines_AZ.md` → —  ·  ← —
- `landing/legal/community-guidelines_BE.md` → —  ·  ← —
- `landing/legal/community-guidelines_DE.md` → —  ·  ← —
- `landing/legal/community-guidelines_EL.md` → —  ·  ← —
- `landing/legal/community-guidelines_EN.md` → —  ·  ← legal/community-guidelines_EN.md, legal/community-guidelines_RU.md
- `landing/legal/community-guidelines_ES.md` → —  ·  ← —
- `landing/legal/community-guidelines_FR.md` → —  ·  ← —
- `landing/legal/community-guidelines_HY.md` → —  ·  ← —
- `landing/legal/community-guidelines_KA.md` → —  ·  ← —
- `landing/legal/community-guidelines_KK.md` → —  ·  ← —
- `landing/legal/community-guidelines_KY.md` → —  ·  ← —
- `landing/legal/community-guidelines_PL.md` → —  ·  ← —
- `landing/legal/community-guidelines_RO.md` → —  ·  ← —
- `landing/legal/community-guidelines_RU.md` → —  ·  ← —
- `landing/legal/community-guidelines_TG.md` → —  ·  ← —
- `landing/legal/community-guidelines_UK.md` → —  ·  ← —
- `landing/legal/community-guidelines_UZ.md` → —  ·  ← —
- `landing/legal/privacy_EN.md` → —  ·  ← docs/00-mechanics_EN.md, docs/00-mechanics_RU.md, legal/privacy-policy_EN.md, legal/privacy-policy_RU.md
- `landing/legal/terms_EN.md` → —  ·  ← legal/terms-of-service_EN.md, legal/terms-of-service_RU.md
- `legal/community-guidelines_EN.md` → landing/legal/community-guidelines_EN.md  ·  ← —
- `legal/community-guidelines_RU.md` → landing/legal/community-guidelines_EN.md  ·  ← —
- `legal/privacy-policy_EN.md` → landing/legal/privacy_EN.md  ·  ← —
- `legal/privacy-policy_RU.md` → landing/legal/privacy_EN.md  ·  ← —
- `legal/terms-of-service_EN.md` → landing/legal/terms_EN.md  ·  ← —
- `legal/terms-of-service_RU.md` → landing/legal/terms_EN.md  ·  ← —

## Внешние сайты → откуда

- github.com: 4
- img.shields.io: 2

## ПРОВЕРКА
- design/DESIGN_SPEC_EN.md: ссылка (./sosed-landing.standalone.html) — файла нет
- design/DESIGN_SPEC_RU.md: ссылка (./sosed-landing.standalone.html) — файла нет
- landing/legal/terms_EN.md: ссылка (/report.html) — файла нет
- landing/legal/terms_EN.md: ссылка (/legal.html) — файла нет
- landing/legal/changes_EN.md: нет пары changes_RU.md (правило 18)
- landing/legal/privacy_EN.md: нет пары privacy_RU.md (правило 18)
- landing/legal/terms_EN.md: нет пары terms_RU.md (правило 18)

# Prerequis Snowflake - Lab CrossLab Industry (Refinery) (Microsoft Fabric x Snowflake)

Installe dans Snowflake le snapshot synthetique Industry / Refinery (performance par
ligne et par shift, semaine du 23 novembre 2026), la semantic view `NATIVE_STAR`, l'agent Cortex `NATIVE_CORTEX`
(« CrossLab Industry (Refinery) »), le warehouse `CROSSLAB_REFINERY_G01_WH` et le role de lecture
`CROSSLAB_REFINERY_G01_READER`.

La suite du lab (agent natif, lecture OneLake / Iceberg, serveur MCP + OAuth pour Foundry,
Data Agent Fabric publie) se deroule pendant le hands-on dans les notebooks guides
de `notebook/`, qui ne sont **pas** executes pendant le setup.

## Installation avec Cortex Code

```bash
git clone https://github.com/bkane8080/snowflake-Microsoft-lab-prereqs-industry.git
cd snowflake-Microsoft-lab-prereqs-industry
```

Ouvrir le dossier dans Cortex Code, puis demander :

> Installe les prerequis Snowflake du lab en suivant AGENTS.md.

Cortex Code confirme le role et le warehouse, puis execute les etapes
00 → 01 → upload CSV → 02 → 03 → 04 → 05 → 06 → 13 → 14 (→ 15 optionnel : affichage dans CoWork).

Question du lab : *Which line missed its good-unit target most in the week of November 23, 2026: low output or rejects?*
Reponse de reference : P02-L03, 14 103 planifiees, 10 259 bonnes, deficit 3 844 = ecart de production 3 259 + 585 rejets.

## Contenu

- `sql/00` a `sql/06` : scripts du kit (warehouse, setup, chargement, validations, semantic view, agent).
- `sql/13` a `sql/16` : role de lecture, recette PASS/FAIL, affichage CoWork, questions d'onboarding.
- `data/` : 5 CSV synthetiques ; `manifest.json` : empreintes, attendus et identifiants Fabric.
- `templates/` : SQL OneLake / Iceberg du kit (repris pas a pas dans le notebook).
- `optional/12_fabric_mcp_connector.sql.template` : connecteur Snowflake -> MCP Fabric, non valide.
- `notebook/CROSSLAB_INDUSTRY_HANDS_ON.ipynb` : hands-on guide, etapes numerotees.
- `notebook/CROSSLAB_INDUSTRY_HANDS_ON_EN.ipynb` : meme hands-on en anglais (SQL identique).
- `AGENTS.md` : procedure detaillee suivie par Cortex Code.
- `fiche-atelier.md`, `participant.md`, `preparation-snowflake.md`, `docs/` : guides du kit.

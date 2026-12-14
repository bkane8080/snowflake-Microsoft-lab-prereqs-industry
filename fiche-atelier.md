# Fiche atelier — Industry

- Workspace Fabric de référence : [wks_refinery_group_01](https://app.powerbi.com/groups/c7fb5dc9-df36-45e4-b955-809aeff196c1/list?ctid=51336baf-4969-42f8-9001-867d642703c5)
- [Lakehouse](https://app.powerbi.com/groups/c7fb5dc9-df36-45e4-b955-809aeff196c1/lakehouses/0540ba4b-da1a-437e-993d-9e9ec93ecd23?ctid=51336baf-4969-42f8-9001-867d642703c5) · [Modèle Power BI](https://app.powerbi.com/groups/c7fb5dc9-df36-45e4-b955-809aeff196c1/datasets/46bf8863-29a7-4dd8-b78a-272b37deadc9?ctid=51336baf-4969-42f8-9001-867d642703c5) · [Rapport Power BI](https://app.powerbi.com/groups/c7fb5dc9-df36-45e4-b955-809aeff196c1/reports/4bf06ae4-e6fd-40ee-8f2f-f0f3ccca7d38?ctid=51336baf-4969-42f8-9001-867d642703c5) · [Data Agent publié](https://app.powerbi.com/groups/c7fb5dc9-df36-45e4-b955-809aeff196c1/aiskills/75e5f390-a6ff-4dd7-8c08-c7f0bc5cb477?ctid=51336baf-4969-42f8-9001-867d642703c5)
- Snowflake : base `CROSSLAB_REFINERY_G01`, schéma `KIT`, warehouse `CROSSLAB_REFINERY_G01_WH`. Compte, rôles et connexion CLI à confirmer par l’organisateur.
- Source Fabric : `operations.DemoShiftPerformance`. Le [manifeste](manifest.json) donne l’endpoint MCP du Data Agent et le chemin MCP Snowflake optionnel.
- Question : Which line missed its good-unit target most in the week of November 23, 2026: low output or rejects?

| Table | Lignes attendues |
| --- | ---: |
| `DemoShiftPerformance` | 1512 |
| `DimProductionDate` | 56 |
| `DimProductionLine` | 9 |
| `DimProductionShift` | 3 |
| `DimProductionProduct` | 10 |

## Résultat de référence

- line: P02-L03
- planned: 14103
- good: 10259
- shortfall: 3844
- output_gap: 3259
- rejected: 585

## État de la recette

Préparation SQL, Cortex, OneLake et connecteurs Snowflake : à valider dans le compte cible.

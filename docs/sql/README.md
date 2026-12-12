# SQL examples

Run `01-schema.sql` as a database administrator in a test PostgreSQL/Supabase project, then configure restricted login roles using `02-roles.sql`. Provision passwords through a secure administrative channel, never in a committed SQL file. `03-grafana.sql` contains individual queries to paste into Grafana (macros are expanded by Grafana, not PostgreSQL). `04-quality.sql` contains diagnostic queries. `05-features-preview.sql` contains optional, undeployed analytical examples.

The schema is based on the original pipeline contract; this is not a database dump or verified migration of the live environment. No existing tables should be overwritten without comparing their definitions and making a backup.

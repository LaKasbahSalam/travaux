# Planning des travaux

Site statique (index.html + supabase.js) servi par Cloudflare Pages, données dans Supabase (tables `travaux_taches`, `travaux_commentaires`).

- `supabase/schema.sql` : tables et règles d'accès (accès libre limité à ces deux tables)
- `supabase/donnees.sql` : données initiales (relançable sans doublons)
- `GUIDE.md` : mise en ligne pas à pas

Cloudflare Pages : Framework None, pas de commande de build, dossier de sortie `/`.

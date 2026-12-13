# Mettre en ligne le site « Planning des travaux » (accès libre)

Base : projet Supabase **Kasbah Analytics**. Hébergement : **GitHub + Cloudflare Pages**. Aucune connexion n'est demandée aux visiteurs.

## 1. Base de données (Supabase > SQL Editor)
1. Nouvel onglet : colle `schema.sql`, puis **Run**. Tu peux le relancer sans risque, même si tu avais lancé l'ancienne version.
2. Nouvel onglet : colle `donnees.sql`, puis **Run**. Le relancer ne crée pas de doublons.
3. Vérifie dans **Table Editor** que `travaux_taches` contient 38 lignes.

## 2. GitHub
Crée le dépôt `travaux`, puis **Add file > Upload files** et téléverse `index.html` et `supabase.js` (contenus dans `site-a-televerser.zip`), puis **Commit**.

## 3. Cloudflare Pages
**Workers & Pages > Create > Pages > Connect to Git** et choisis `travaux`. Framework **None**, sans commande de build, dossier de sortie `/`, puis **Save and Deploy**. L'adresse obtenue (`….pages.dev`) est celle du site.

## Ce qui est ouvert, et ce qui ne l'est pas
- Toute personne qui a l'adresse du site peut voir les tâches, en ajouter, les modifier, les supprimer et commenter.
- Les commentaires ne peuvent pas être effacés depuis le site, seulement depuis Supabase.
- Seules les tables `travaux_taches` et `travaux_commentaires` sont ouvertes. Aucune autre donnée de Kasbah Analytics n'est accessible.
- Si quelqu'un abîme les données, relancer `donnees.sql` remet les tâches d'origine qui ont été supprimées.

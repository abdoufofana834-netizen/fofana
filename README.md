# Installation du Shopify CLI (Windows)

Script d'installation automatique du [Shopify CLI](https://shopify.dev/docs/api/shopify-cli).

## Utilisation

Téléchargez `install-shopify-cli.ps1`, ouvrez **PowerShell** dans le dossier
qui le contient, puis lancez :

```powershell
powershell -ExecutionPolicy Bypass -File .\install-shopify-cli.ps1
```

Le script :

1. installe **Git** s'il est absent (requis par le CLI pour les thèmes et les apps) ;
2. installe le **Shopify CLI** via `winget` ;
3. si `winget` est indisponible ou échoue, bascule sur **npm**, en installant
   Node.js au préalable si nécessaire ;
4. vérifie que la commande `shopify` répond.

## Installation manuelle

Si vous préférez ne pas passer par le script :

```powershell
winget install --id Shopify.ShopifyCLI --exact
```

Ou via npm, qui exige **Node.js 22.12.0 ou plus** (contrainte `engines` de
`@shopify/cli` 4.x) :

```powershell
npm install -g @shopify/cli@latest
```

## Vérification

Fermez puis rouvrez votre terminal — le `PATH` n'est rechargé qu'au démarrage
d'une nouvelle session — et lancez :

```powershell
shopify version
```

## Premiers pas

Aucune commande de connexion séparée n'est nécessaire. Lancez une commande
depuis le dossier de votre projet et le navigateur s'ouvrira pour
l'authentification :

```powershell
shopify theme dev --store votre-boutique.myshopify.com
```

## Problèmes courants

| Symptôme | Cause | Solution |
| --- | --- | --- |
| `shopify` : commande introuvable | Le `PATH` de la session en cours date d'avant l'installation | Fermer et rouvrir le terminal |
| npm refuse l'installation globale | Droits insuffisants sur le dossier global de npm | Relancer PowerShell en tant qu'administrateur |
| `winget` introuvable | App Installer absent ou Windows trop ancien | Le script bascule seul sur npm |

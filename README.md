# Installation du Shopify CLI (Windows)

Script d'installation automatique du [Shopify CLI](https://shopify.dev/docs/api/shopify-cli).

## Utilisation

### En une commande (recommandé)

Ouvrez **PowerShell** et collez cette ligne — elle télécharge le script dans
votre dossier temporaire puis l'exécute :

```powershell
$s = "$env:TEMP\install-shopify-cli.ps1"; irm https://raw.githubusercontent.com/abdoufofana834-netizen/fofana/claude/shopify-cli-install-78yl6l/install-shopify-cli.ps1 -OutFile $s; powershell -ExecutionPolicy Bypass -File $s
```

Le script s'exécute dans un processus séparé : s'il s'interrompt sur une
erreur, votre terminal reste ouvert avec le message affiché.

### Depuis le fichier téléchargé

Téléchargez `install-shopify-cli.ps1`, ouvrez **PowerShell** dans le dossier
qui le contient, puis lancez :

```powershell
powershell -ExecutionPolicy Bypass -File .\install-shopify-cli.ps1
```

### Ce que fait le script

1. installe **Git** s'il est absent (requis par le CLI pour les thèmes et les apps) ;
2. installe **Node.js LTS** s'il est absent ou trop ancien ;
3. installe le **Shopify CLI** via `npm` ;
4. vérifie que la commande `shopify` répond.

## Installation manuelle

Si vous préférez ne pas passer par le script, installez d'abord
**Node.js 22.12.0 ou plus** (contrainte `engines` de `@shopify/cli` 4.x),
puis :

```powershell
npm install -g @shopify/cli@latest
```

> **Pas de paquet winget.** Shopify ne publie aucun manifeste dans
> [microsoft/winget-pkgs](https://github.com/microsoft/winget-pkgs) : une
> commande du type `winget install --id Shopify.ShopifyCLI` échoue avec
> « Aucun package ne correspond aux critères sélectionnés ». `npm` est la
> seule voie d'installation automatisable sous Windows.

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
| `winget` introuvable | App Installer absent ou Windows trop ancien | Installer Node.js à la main, puis `npm install -g @shopify/cli@latest` |

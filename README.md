# DevPod 🚀

![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)
![Bash](https://img.shields.io/badge/bash-5.0%2B-brightgreen.svg)
![License](https://img.shields.io/badge/license-MIT-green.svg)

> Un gestionnaire d'environnements de développement léger, portable et 100% Bash, permettant de créer et gérer des environnements isolés sans dépendances externes.

## 📑 Table des matières

- [Fonctionnalités](#-fonctionnalités)
- [Prérequis](#-prérequis)
- [Installation](#-installation)
- [Utilisation](#-utilisation)
- [Structure](#-structure)
- [Documentation](#-documentation)
- [Contribution](#-contribution)
- [Licence](#-licence)

## ✨ Fonctionnalités

- **Environnements Isolés** : Création d'environnements de développement autonomes
  - Python 🐍
  - Node.js 💚
  - Java ☕
- **Performance** :
  - Mode fork pour exécution parallèle (`-f`) 🍴
  - Mode thread pour installation rapide (`-t`) 🧵
- **Sécurité** :
  - Isolation via sous-shell (`-s`) 🛡️
  - Gestion des permissions admin 🔐
- **Monitoring** :
  - Logs horodatés détaillés 📝
  - Traçabilité des opérations 🔍

## 💻 Prérequis

- Bash 5.0 ou supérieur
- Système Unix/Linux ou macOS
- Droits d'écriture dans `/var/log` (ou spécifier un dossier alternatif)

## 🚀 Installation

```bash
# Cloner le dépôt
git clone https://github.com/votre-utilisateur/devpod.git

# Accéder au répertoire
cd devpod

# Rendre le script exécutable
chmod +x bin/devpod.sh

# Optionnel : Ajouter à votre PATH
export PATH="$PATH:$PWD/bin"
```

## 📖 Utilisation

### Commandes de base

```bash
# Afficher l'aide
./bin/devpod.sh -h

# Créer un environnement Python
./bin/devpod.sh -c python

# Créer un environnement Node.js avec options avancées
./bin/devpod.sh -c node -f -t -s

# Charger un environnement existant
./bin/devpod.sh -l python
```

### Options disponibles

| Option | Description | Exemple |
|--------|-------------|---------|
| `-c [lang]` | Crée un nouvel environnement | `-c python` |
| `-l [env_name]` | Charge un environnement existant | `-l node` |
| `-f` | Mode fork (parallèle) | `-c java -f` |
| `-t` | Mode thread pour installation | `-c python -t` |
| `-s` | Lance en sous-shell isolé | `-l node -s` |
| `-r` | Réinitialise (admin) | `sudo ./devpod.sh -r` |
| `-L [dir]` | Dossier de logs personnalisé | `-L ~/logs` |
| `-h` | Affiche l'aide | `-h` |

### Codes de retour

| Code | Description |
|------|-------------|
| `0` | Succès |
| `100` | Option invalide |
| `101` | Paramètre manquant |

## 📁 Structure

```
devpod/
├── bin/            # Exécutables
│   └── devpod.sh   # Script principal
├── environments/   # Environnements
│   ├── python/     # Env Python
│   ├── node/       # Env Node.js
│   └── java/       # Env Java
├── lib/           # Bibliothèques
├── src/           # Code source
└── docs/          # Documentation
```

## 📝 Documentation

### Système de logs

Les logs sont stockés par défaut dans `/var/log/devpod/history.log` avec le format :
```
YYYY-MM-DD-HH-MM-SS : username : LEVEL : message
```

Exemple de log :
```
2024-01-20-14-30-45 : john : INFO : Création de l'environnement Python
2024-01-20-14-30-46 : john : INFO : Installation des dépendances
```

### Environnements générés

Chaque environnement créé contient :
```
env_name/
├── bin/     # Binaires et scripts
├── src/     # Code source
├── lib/     # Bibliothèques
└── .bashrc  # Configuration shell
```

## 🤝 Contribution

1. Fork le projet
2. Créez votre branche (`git checkout -b feature/AmazingFeature`)
3. Committez vos changements (`git commit -m 'Add some AmazingFeature'`)
4. Push vers la branche (`git push origin feature/AmazingFeature`)
5. Ouvrez une Pull Request

## 📄 Licence

Ce projet est sous licence MIT - voir le fichier [LICENSE](LICENSE) pour plus de détails.

## 👥 Auteurs

- **[Abdelali Saadali]** - *Travail initial* - [GitHub](https://github.com/AbdelaliSaadali)

## 🙏 Remerciements

- ENSET Mohammedia pour le cadre du projet
- Tous les contributeurs qui participent à l'amélioration de DevPod

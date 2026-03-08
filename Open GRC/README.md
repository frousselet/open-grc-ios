# Open GRC - iOS/iPadOS

Application mobile de gestion de la Gouvernance, des Risques et de la Conformité (GRC) pour iOS et iPadOS.

## 🎯 Fonctionnalités

### 📊 Tableau de bord
- Vue d'ensemble des KPI en temps réel
- Suivi des risques critiques
- Progression des objectifs
- Statistiques globales par périmètre

### 🏛 Gouvernance (Context & Organisation)
- **Périmètres** : Hiérarchie organisationnelle avec versioning et workflow d'approbation
- **Sites** : Emplacements physiques et logiques avec hiérarchie
- **Enjeux** : Analyse PESTLE des enjeux stratégiques internes/externes
- **Parties intéressées** : Gestion des stakeholders avec matrice influence/intérêt
- **Objectifs** : Suivi des objectifs métier et sécurité avec KPI
- **Activités** : Processus métier hiérarchiques avec niveaux de criticité

### 📦 Gestion des actifs
- **Actifs essentiels** : Processus et informations avec valorisation DIC (Disponibilité, Intégrité, Confidentialité)
- **Actifs de support** : Infrastructure IT avec gestion du cycle de vie (EOL, garantie)
- **Dépendances** : Mapping essentiel ↔ support avec détection SPOF et redondance
- **Groupes d'actifs** : Organisation logique des actifs
- **Valorisations** : Historique d'évaluation DIC

### ⚠️ Gestion des risques
- **Risques** : Évaluation à 3 niveaux (initial, actuel, résiduel)
- **Catalogue de menaces** : Menaces réutilisables par type et origine
- **Catalogue de vulnérabilités** : Vulnérabilités avec références CVE
- **Scénarios ISO 27005** : Analyse menace × vulnérabilité
- **Plans de traitement** : Actions structurées avec coûts et progression
- **Acceptation formelle** : Enregistrement avec expiration et conditions

### ✅ Conformité
- **Référentiels** : ISO 27001, GDPR, NIS2, etc. avec juridiction
- **Sections hiérarchiques** : Structure organisée des frameworks
- **Exigences** : Statut de conformité, gap analysis et preuves
- **Évaluations** : Audits avec calcul automatique du taux de conformité
- **Plans d'action** : Remédiation des écarts avec priorités
- **Mappings inter-référentiels** : Correspondances équivalent/partiel/inclut/lié

## 🏗 Architecture technique

### Modèles de données (SwiftData)

```
Models/
├── BaseModel.swift           # Protocole GRCModel, enums communs (DIC, ApprovalStatus)
├── Governance/
│   ├── Scope.swift          # Périmètres hiérarchiques
│   ├── Site.swift           # Sites physiques/logiques
│   ├── Issue.swift          # Enjeux PESTLE
│   ├── Stakeholder.swift    # Parties intéressées
│   ├── Objective.swift      # Objectifs avec KPI
│   └── Activity.swift       # Activités/processus
├── Assets/
│   ├── EssentialAsset.swift      # Actifs essentiels + DIC
│   ├── SupportAsset.swift        # Actifs de support + lifecycle
│   ├── AssetDependency.swift     # Dépendances + SPOF
│   ├── AssetGroup.swift          # Groupes logiques
│   └── AssetValuation.swift      # Historique DIC
├── Risk/
│   ├── Risk.swift                # Risques à 3 niveaux
│   ├── Threat.swift              # Catalogue de menaces
│   ├── Vulnerability.swift       # Catalogue de vulnérabilités
│   ├── RiskScenario.swift        # Scénarios ISO 27005
│   ├── TreatmentPlan.swift       # Plans + actions de traitement
│   └── RiskAcceptance.swift      # Acceptations formelles
└── Compliance/
    ├── Framework.swift                # Référentiels réglementaires
    ├── FrameworkSection.swift         # Sections hiérarchiques
    ├── ComplianceRequirement.swift    # Exigences + gap
    ├── ComplianceAssessment.swift     # Évaluations + résultats
    ├── ActionPlan.swift               # Plans d'action gap
    └── RequirementMapping.swift       # Mappings inter-frameworks
```

### Caractéristiques communes des modèles

Tous les modèles implémentent le protocole `GRCModel` :
- `id: UUID` - Identifiant unique
- `version: Int` - Versioning automatique
- `createdAt: Date` - Date de création
- `updatedAt: Date` - Date de modification
- `isActive: Bool` - Soft delete

### Relations clés

- **Hiérarchies** : Scope, Site, Activity, FrameworkSection supportent parent/children
- **Périmètres** : La plupart des entités sont liées à un Scope pour le tenancy
- **DIC Inheritance** : Les SupportAsset héritent automatiquement du max DIC des EssentialAsset liés
- **Workflow d'approbation** : Scope, Risk, ComplianceRequirement supportent les statuts draft/submitted/approved
- **Audit trail** : Toutes les modifications sont tracées via version et updatedAt

## 🎨 Interface utilisateur

### Navigation principale (TabView)
1. **Tableau de bord** : KPI et vues synthétiques
2. **Gouvernance** : Context & organisation
3. **Actifs** : Asset management
4. **Risques** : Risk management
5. **Conformité** : Compliance tracking

### Adaptations iOS/iPadOS
- **iPad** : NavigationSplitView avec sidebar pour navigation hiérarchique
- **iPhone** : NavigationStack avec drill-down compact
- **Widgets** : Dashboard KPI pour l'écran d'accueil
- **Live Activities** : Suivi des approbations en temps réel

## 📡 Synchronisation (À venir)

L'architecture prévoit :
- Client REST API avec JWT pour l'authentification
- WebSocket pour les mises à jour temps réel du dashboard
- Cache local SwiftData pour mode hors-ligne
- Sync bidirectionnel avec résolution de conflits

## 🔐 Authentification (À venir)

- Support JWT avec token rotation
- Passkey (FIDO2 WebAuthn) avec FaceID/TouchID
- RBAC avec 6 groupes système et permissions granulaires
- Tenancy basé sur les Scopes

## 📊 Indicateurs et métriques

### Indicateurs prédéfinis
- Taux de conformité global (calculé automatiquement)
- Taux de traitement des risques
- Progression des objectifs
- Nombre de risques critiques
- Actifs EOL/garantie expirée

### Indicateurs personnalisés
- KPI manuels (nombre, booléen, pourcentage)
- Seuils critiques configurables
- Historique des mesures
- Graphiques sparkline

## 🚀 Prochaines étapes

1. ✅ **Modèles SwiftData** - Terminé
2. ✅ **Navigation de base** - Terminé
3. 🔄 **Vues détaillées** - En cours
4. ⏳ **Client API REST**
5. ⏳ **WebSocket pour dashboard temps réel**
6. ⏳ **Authentification JWT + Passkey**
7. ⏳ **Widgets iOS**
8. ⏳ **Export Excel**
9. ⏳ **Graphiques et matrices de risques**
10. ⏳ **Mode hors-ligne avec sync**

## 📝 Notes de développement

### Conventions de nommage
- Types enum : PascalCase avec suffixe "Type", "Status", "Level"
- Relations inverses : toujours spécifiées avec `@Relationship(inverse:)`
- Propriétés calculées : préfixées par verbe (`isActive`, `hasGap`, `needsReview`)

### Gestion des couleurs
Les niveaux (DIC, Risk, Impact, etc.) exposent une propriété `color: String` retournant un nom de couleur système :
- `"green"`, `"yellow"`, `"orange"`, `"red"`, `"blue"`, `"gray"`

### Valeurs limitées
Échelles 1-5 pour vraisemblance et impact, automatiquement contraintes dans les initialisateurs avec `max(1, min(5, value))`

## 📄 Licence

Open source - Projet Open GRC par François Rousselet

---

**Version** : 1.0.0  
**Dernière mise à jour** : 08/03/2026

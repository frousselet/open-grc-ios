# Changelog - Open GRC iOS/iPadOS

## [1.0.0] - 2026-03-08

### Corrections de build

#### Fix: Mot-clé réservé `internal`
**Problème** : Le compilateur Swift retournait des erreurs car `internal` est un mot-clé réservé pour le contrôle d'accès.

**Solution** : Utilisation de backticks pour encadrer le mot-clé dans les énumérations :
- ✅ `StakeholderType.internal` → `StakeholderType.\`internal\``
- ✅ `IssueType.internal` → `IssueType.\`internal\``
- ✅ `ThreatOrigin.internal` → `ThreatOrigin.\`internal\``

**Fichiers modifiés** :
- `ModelsGovernanceStakeholder.swift`
- `ModelsGovernanceIssue.swift`
- `ModelsRiskThreat.swift`

#### Fix: Conflit de noms de propriété `version`
**Problème** : La classe `SupportAsset` avait deux propriétés nommées `version` :
1. `var version: Int` - Pour le versioning GRC (hérité de `GRCModel`)
2. `var version: String?` - Pour la version du produit logiciel/matériel

Cela causait une erreur de macro SwiftData : "Circular reference resolving attached macro 'Relationship'"

**Solution** : Renommage de la deuxième propriété en `productVersion` :
- ❌ `var version: String?` 
- ✅ `var productVersion: String?` // Version du produit (ex: "2.1.3")

**Fichiers modifiés** :
- `ModelsAssetsSupportAsset.swift`

### État du projet

✅ **27 modèles SwiftData** créés et compilant sans erreur  
✅ **Interface de base** avec TabView et Dashboard  
✅ **Thème** avec composants réutilisables  
✅ **Documentation** complète (README + PROJECT_STATUS)  

### Prochaines étapes

- [ ] Créer les vues de liste pour chaque module
- [ ] Implémenter les formulaires d'édition
- [ ] Ajouter l'authentification JWT + Passkey
- [ ] Développer le client API REST
- [ ] Intégrer WebSocket pour le dashboard temps réel

---

## Conventions de nommage établies

### Propriétés réservées sur tous les modèles GRC
```swift
var id: UUID              // Identifiant unique
var version: Int          // Versioning GRC (incrémenté automatiquement)
var createdAt: Date       // Date de création
var updatedAt: Date       // Date de dernière modification
var isActive: Bool        // Soft delete
```

### Propriétés spécifiques aux produits
- `productVersion: String?` - Version d'un logiciel/matériel (ex: "2.1.3", "iOS 18")
- `frameworkVersion: String?` - Version d'un référentiel (ex: "2022", "v1.0")

### Mots-clés réservés Swift nécessitant des backticks
Quand vous utilisez ces identificateurs comme valeur d'enum, encadrez-les avec des backticks :
- `internal` → \`internal\`
- `static` → \`static\`
- `class` → \`class\`
- `private` → \`private\`
- etc.

---

**Date** : 08 mars 2026  
**Version** : 1.0.0  
**Statut** : ✅ Build réussie

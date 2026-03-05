---
description: Desplegar nueva versión con script automático (X.X.XX)
---

# Workflow: Desplegar Nueva Versión

Este workflow automatiza la resubida de código asegurando el patrón estricto `X.X.XX` para el versionado de release.

## Pasos

// turbo-all

1. **Ejecutar el script de release**

```bash
npm run release "Descripción del cambio"
```

## Notas Importantes

- El script de release (`scripts/auto-push.js`) se encarga automáticamente de todo.
- Lee la versión actual, la incrementa (siguiendo que si patch llega a 100 vuelve a 00 y suma 1 al minor)
- Ejecuta `git add`, `git commit`, `git tag` y `git push`.
- Siempre añade la `v` al principio del tag (ej. `v1.0.01`).

## Verificación

Para verificar que el tag se subió correctamente:

```bash
git tag -l
git ls-remote --tags origin
```

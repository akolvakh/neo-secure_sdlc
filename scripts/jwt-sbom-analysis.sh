#!/bin/bash
# jwt-sbom-analysis.sh

echo "🔍 JWT Libraries SBOM Analysis"
echo "================================"

# Cleanup
rm -rf ~/jwt-analysis
mkdir -p ~/jwt-analysis && cd ~/jwt-analysis

# 1. jsonwebtoken analysis
echo ""
echo "📦 Analyzing jsonwebtoken@8.5.1..."
npm init -y > /dev/null 2>&1
npm install jsonwebtoken@8.5.1 --silent

syft scan dir:. -o cyclonedx-json > sbom-jsonwebtoken.json 2>/dev/null

JWT_COMPONENTS=$(jq '.components | length' sbom-jsonwebtoken.json)
echo "  ✅ Total components: $JWT_COMPONENTS"

# 2. Clean for jose
rm -rf node_modules package-lock.json

# 3. jose analysis
echo ""
echo "📦 Analyzing jose@4.15.0..."
npm install jose@4.15.0 --silent

syft scan dir:. -o cyclonedx-json > sbom-jose.json 2>/dev/null

JOSE_COMPONENTS=$(jq '.components | length' sbom-jose.json)
echo "  ✅ Total components: $JOSE_COMPONENTS"

# 4. Comparison
echo ""
echo "📊 Comparison:"
echo "  jsonwebtoken: $JWT_COMPONENTS components"
echo "  jose:         $JOSE_COMPONENTS components"
echo "  Reduction:    $((JWT_COMPONENTS - JOSE_COMPONENTS)) components (-$(( (JWT_COMPONENTS - JOSE_COMPONENTS) * 100 / JWT_COMPONENTS ))%)"

# 5. Save results
mv sbom-*.json ~/Desktop/GOITSEC/homeworks/lab-5/
echo ""
echo "✅ SBOM files saved to ~/Desktop/GOITSEC/homeworks/lab-5/"
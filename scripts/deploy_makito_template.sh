#!/bin/bash
# ──────────────────────────────────────────────────────────────────────
# Deploy "Makito Proposal Template" to a Salesforce org
# Requires: sf CLI v2 authenticated against the target org
#
# Usage:
#   bash scripts/deploy_makito_template.sh [TARGET_ORG_ALIAS]
#
# If TARGET_ORG_ALIAS is omitted, it uses the default org.
# ──────────────────────────────────────────────────────────────────────

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DOCX_FILE="${SCRIPT_DIR}/Makito_Proposal_Template.docx"
ORG_ALIAS="${1:-}"

if [ ! -f "$DOCX_FILE" ]; then
    echo "ERROR: No se encontró el archivo .docx en: $DOCX_FILE"
    echo "Ejecuta primero: python3 scripts/generate_makito_proposal_template.py"
    exit 1
fi

ORG_FLAG=""
if [ -n "$ORG_ALIAS" ]; then
    ORG_FLAG="--target-org $ORG_ALIAS"
fi

echo "══════════════════════════════════════════════════════════════"
echo "  Deploying Makito Proposal Template"
echo "══════════════════════════════════════════════════════════════"

# ── Step 1: Get org info ──────────────────────────────────────────
echo ""
echo "→ Step 1: Obteniendo información de la org..."
ORG_INFO=$(sf org display $ORG_FLAG --json 2>/dev/null)
INSTANCE_URL=$(echo "$ORG_INFO" | python3 -c "import sys,json; print(json.load(sys.stdin)['result']['instanceUrl'])")
ACCESS_TOKEN=$(echo "$ORG_INFO" | python3 -c "import sys,json; print(json.load(sys.stdin)['result']['accessToken'])")
echo "  Org: $INSTANCE_URL"

# ── Step 2: Upload .docx as ContentVersion ────────────────────────
echo ""
echo "→ Step 2: Subiendo el archivo .docx como ContentVersion..."

DOCX_BASE64=$(base64 < "$DOCX_FILE")

UPLOAD_RESPONSE=$(curl -s -X POST "${INSTANCE_URL}/services/data/v66.0/sobjects/ContentVersion" \
    -H "Authorization: Bearer ${ACCESS_TOKEN}" \
    -H "Content-Type: application/json" \
    -d "{
        \"Title\": \"Makito_Proposal_Template\",
        \"PathOnClient\": \"Makito_Proposal_Template.docx\",
        \"VersionData\": \"${DOCX_BASE64}\"
    }")

CV_ID=$(echo "$UPLOAD_RESPONSE" | python3 -c "import sys,json; print(json.load(sys.stdin).get('id',''))" 2>/dev/null || echo "")

if [ -z "$CV_ID" ]; then
    echo "  ERROR al subir ContentVersion:"
    echo "  $UPLOAD_RESPONSE"
    exit 1
fi
echo "  ContentVersion ID: $CV_ID"

# Get ContentDocumentId
echo "  Obteniendo ContentDocumentId..."
CD_QUERY=$(curl -s "${INSTANCE_URL}/services/data/v66.0/query?q=SELECT+ContentDocumentId+FROM+ContentVersion+WHERE+Id='${CV_ID}'" \
    -H "Authorization: Bearer ${ACCESS_TOKEN}")
CD_ID=$(echo "$CD_QUERY" | python3 -c "import sys,json; print(json.load(sys.stdin)['records'][0]['ContentDocumentId'])")
echo "  ContentDocument ID: $CD_ID"

# ── Step 3: Create DocumentTemplate ──────────────────────────────
echo ""
echo "→ Step 3: Creando DocumentTemplate..."

TEMPLATE_RESPONSE=$(curl -s -X POST "${INSTANCE_URL}/services/data/v66.0/sobjects/DocumentTemplate" \
    -H "Authorization: Bearer ${ACCESS_TOKEN}" \
    -H "Content-Type: application/json" \
    -d '{
        "Name": "Makito_Proposal_Template",
        "Type": "Microsoft365Word",
        "TokenMappingType": "JSON",
        "TokenMappingMethodType": "ContextService",
        "IsActive": true
    }')

DT_ID=$(echo "$TEMPLATE_RESPONSE" | python3 -c "import sys,json; print(json.load(sys.stdin).get('id',''))" 2>/dev/null || echo "")

if [ -z "$DT_ID" ]; then
    echo "  ERROR al crear DocumentTemplate:"
    echo "  $TEMPLATE_RESPONSE"
    echo ""
    echo "  Si el Type 'Microsoft365Word' no funciona, prueba con 'MicrosoftWord'."
    echo "  Revisa los valores válidos de tu org."
    exit 1
fi
echo "  DocumentTemplate ID: $DT_ID"

# ── Step 4: Link template to content (DocumentTemplateContentDoc) ─
echo ""
echo "→ Step 4: Vinculando template con el archivo Word..."

LINK_RESPONSE=$(curl -s -X POST "${INSTANCE_URL}/services/data/v66.0/sobjects/DocumentTemplateContentDoc" \
    -H "Authorization: Bearer ${ACCESS_TOKEN}" \
    -H "Content-Type: application/json" \
    -d "{
        \"DocumentTemplateId\": \"${DT_ID}\",
        \"ContentDocumentId\": \"${CD_ID}\"
    }")

LINK_ID=$(echo "$LINK_RESPONSE" | python3 -c "import sys,json; print(json.load(sys.stdin).get('id',''))" 2>/dev/null || echo "")

if [ -z "$LINK_ID" ]; then
    echo "  ERROR al vincular:"
    echo "  $LINK_RESPONSE"
    exit 1
fi
echo "  DocumentTemplateContentDoc ID: $LINK_ID"

# ── Done ──────────────────────────────────────────────────────────
echo ""
echo "══════════════════════════════════════════════════════════════"
echo "  ✓ Template desplegado con éxito"
echo "══════════════════════════════════════════════════════════════"
echo ""
echo "  DocumentTemplate:           $DT_ID"
echo "  ContentDocument (Word):     $CD_ID"
echo "  ContentVersion:             $CV_ID"
echo "  DocumentTemplateContentDoc: $LINK_ID"
echo ""
echo "  Siguiente paso:"
echo "  1. Ve a Setup > Document Templates"
echo "  2. Abre 'Makito_Proposal_Template'"
echo "  3. Configura el Context Mapping y Context Definition"
echo "     (usa los mismos que RLM_QuoteProposal_CS)"
echo "  4. Ve a un Quote > Create Proposal y selecciona el template"
echo ""

import json, subprocess, sys, time, os

SPACE_ID = "0ZuJ6000000tQ4HKAU"
API_VERSION = "v66.0"

def get_org_info():
    result = subprocess.run(
        ["sf", "org", "display", "--json"],
        capture_output=True, text=True,
        cwd="/Users/mgalnaresmilano/Desktop/Cursor.ia/Makito"
    )
    data = json.loads(result.stdout)["result"]
    return data["accessToken"], data["instanceUrl"]

def upload_content_version(token, instance, filepath, title):
    """Upload file as ContentVersion and return ContentDocumentId + download URL."""
    filename = os.path.basename(filepath)
    result = subprocess.run([
        "curl", "-s",
        "-X", "POST",
        f"{instance}/services/data/{API_VERSION}/sobjects/ContentVersion",
        "-H", f"Authorization: Bearer {token}",
        "-H", "Content-Type: multipart/form-data",
        "-F", f"entity_content={json.dumps({'Title': title, 'PathOnClient': filename, 'Origin': 'C'})};type=application/json",
        "-F", f"VersionData=@{filepath};type=image/png"
    ], capture_output=True, text=True)
    resp = json.loads(result.stdout)
    if not resp.get("success"):
        print(f"  ERROR uploading {filename}: {resp}")
        return None, None
    cv_id = resp["id"]

    query = f"SELECT ContentDocumentId FROM ContentVersion WHERE Id = '{cv_id}'"
    qr = subprocess.run([
        "curl", "-s",
        f"{instance}/services/data/{API_VERSION}/query/?q={query.replace(' ', '+')}",
        "-H", f"Authorization: Bearer {token}"
    ], capture_output=True, text=True)
    cd_id = json.loads(qr.stdout)["records"][0]["ContentDocumentId"]
    download_url = f"{instance}/sfc/servlet.shepherd/document/download/{cd_id}"
    return cv_id, download_url


IMAGES = [
    {
        "file": "turmon-tres-cuartos-azul.png",
        "title": "21094 · Turmon · Tres cuartos · Azul marino",
        "altText": "Mochila Turmon en azul marino, vista tres cuartos, tejido RPET 600D",
        "urlName": "21094-turmon-tres-cuartos-azul",
        "externalId": "makito_21094_tres_cuartos_azul",
        "apiName": "makito_21094_tres_cuartos_azul"
    },
    {
        "file": "turmon-frente-azul.png",
        "title": "21094 · Turmon · Frente · Azul marino",
        "altText": "Mochila Turmon en azul marino, vista frontal con etiqueta RPET",
        "urlName": "21094-turmon-frente-azul",
        "externalId": "makito_21094_frente_azul",
        "apiName": "makito_21094_frente_azul"
    },
    {
        "file": "turmon-tres-cuartos-azul-alt.png",
        "title": "21094 · Turmon · Tres cuartos (alt) · Azul marino",
        "altText": "Mochila Turmon azul marino, perfil y bolsillo frontal",
        "urlName": "21094-turmon-tres-cuartos-azul-alt",
        "externalId": "makito_21094_tres_cuartos_azul_alt",
        "apiName": "makito_21094_tres_cuartos_azul_alt"
    },
    {
        "file": "turmon-frente-gris.png",
        "title": "21094 · Turmon · Frente · Gris",
        "altText": "Mochila Turmon en gris jaspeado, vista frontal con etiqueta RPET",
        "urlName": "21094-turmon-frente-gris",
        "externalId": "makito_21094_frente_gris",
        "apiName": "makito_21094_frente_gris"
    },
    {
        "file": "turmon-frente-gris-alt.png",
        "title": "21094 · Turmon · Frente (alt) · Gris oscuro",
        "altText": "Mochila Turmon gris oscuro, vista frontal",
        "urlName": "21094-turmon-frente-gris-alt",
        "externalId": "makito_21094_frente_gris_alt",
        "apiName": "makito_21094_frente_gris_alt"
    },
    {
        "file": "turmon-detalle-hebillas.png",
        "title": "21094 · Turmon · Detalle · Hebillas y tejido",
        "altText": "Detalle de hebillas y tejido azul jaspeado, mochila Turmon",
        "urlName": "21094-turmon-detalle-hebillas",
        "externalId": "makito_21094_detalle_hebillas",
        "apiName": "makito_21094_detalle_hebillas"
    },
    {
        "file": "turmon-interior-cierre-cordon.png",
        "title": "21094 · Turmon · Interior · Cierre cordon",
        "altText": "Interior del compartimento principal con cierre de cordon, mochila Turmon",
        "urlName": "21094-turmon-interior-cierre-cordon",
        "externalId": "makito_21094_interior_cierre_cordon",
        "apiName": "makito_21094_interior_cierre_cordon"
    },
    {
        "file": "turmon-vista-trasera-azul.png",
        "title": "21094 · Turmon · Trasera · Arnes · Azul marino",
        "altText": "Vista trasera con acolchado y correas de ajuste, mochila Turmon azul marino",
        "urlName": "21094-turmon-vista-trasera-azul",
        "externalId": "makito_21094_vista_trasera_azul",
        "apiName": "makito_21094_vista_trasera_azul"
    },
]

IMAGES_DIR = "/Users/mgalnaresmilano/Desktop/Cursor.ia/Makito/demo-salesforce-cms-makito/cms-import/_media/images"


def create_cms_content_batch(token, instance, items):
    """Create CMS content items via batch API using direct file upload."""
    batch_requests = []
    for item in items:
        batch_requests.append({
            "method": "Post",
            "url": f"/{API_VERSION}/connect/cms/contents/",
            "richInput": {
                "apiName": item["apiName"],
                "contentSpaceOrFolderId": SPACE_ID,
                "contentBody": {
                    "altText": item["altText"],
                    "sfdc_cms:media": {
                        "source": {
                            "mimeType": "image/png",
                            "type": "url",
                            "url": item["downloadUrl"]
                        },
                        "url": item["downloadUrl"]
                    }
                },
                "contentType": "sfdc_cms__image",
                "externalId": item["externalId"],
                "title": item["title"],
                "urlName": item["urlName"]
            }
        })

    body = json.dumps({"batchRequests": batch_requests})
    result = subprocess.run([
        "curl", "-s",
        "-X", "POST",
        f"{instance}/services/data/{API_VERSION}/connect/batch",
        "-H", f"Authorization: Bearer {token}",
        "-H", "Content-Type: application/json",
        "-d", body
    ], capture_output=True, text=True)
    return json.loads(result.stdout)


def publish_content(token, instance, content_ids):
    body = json.dumps({
        "description": "Galeria Mochila Turmon 21094 - demo Makito",
        "contentIds": content_ids
    })
    result = subprocess.run([
        "curl", "-s",
        "-X", "POST",
        f"{instance}/services/data/{API_VERSION}/connect/cms/contents/publish",
        "-H", f"Authorization: Bearer {token}",
        "-H", "Content-Type: application/json",
        "-d", body
    ], capture_output=True, text=True)
    return json.loads(result.stdout)


def main():
    print("=== Salesforce CMS Upload — Mochila Turmon 21094 ===\n")

    print("[1/4] Obteniendo credenciales de la org...")
    token, instance = get_org_info()
    print(f"  Org: {instance}\n")

    print("[2/4] Subiendo imagenes como ContentVersion...")
    for img in IMAGES:
        filepath = os.path.join(IMAGES_DIR, img["file"])
        print(f"  Subiendo {img['file']}...", end=" ", flush=True)
        cv_id, dl_url = upload_content_version(token, instance, filepath, img["title"])
        if cv_id:
            img["downloadUrl"] = dl_url
            img["cvId"] = cv_id
            print(f"OK ({cv_id})")
        else:
            print("FALLO")
            sys.exit(1)

    print(f"\n[3/4] Creando {len(IMAGES)} contenidos CMS via Batch API...")
    batch_result = create_cms_content_batch(token, instance, IMAGES)

    content_ids = []
    if "results" in batch_result:
        for i, res in enumerate(batch_result["results"]):
            status = res.get("statusCode", "?")
            if status == 201:
                mc_id = res["result"].get("managedContentId", "?")
                content_ids.append(mc_id)
                print(f"  {IMAGES[i]['title']} → CREADO ({mc_id})")
            else:
                print(f"  {IMAGES[i]['title']} → ERROR {status}: {json.dumps(res.get('result', res), indent=2)}")
    else:
        print(f"  Respuesta inesperada: {json.dumps(batch_result, indent=2)}")

    if content_ids:
        print(f"\n[4/4] Publicando {len(content_ids)} contenidos...")
        pub_result = publish_content(token, instance, content_ids)
        print(f"  Resultado: {json.dumps(pub_result, indent=2)}")
    else:
        print("\n[4/4] No hay contenidos para publicar.")

    print("\n=== Completado ===")


if __name__ == "__main__":
    main()

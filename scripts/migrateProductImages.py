#!/usr/bin/env python3
"""
Download product images from regalospublicitarios.com (hotlink-protected)
and re-upload them to Salesforce as ContentVersion files,
then update Product2.DisplayUrl with Salesforce-hosted URLs.
"""
import json, subprocess, sys, os, time, base64, tempfile

PROJECT_DIR = "/Users/mgalnaresmilano/Desktop/Cursor.ia/Makito"
API_VERSION = "v66.0"
IMAGES_DIR = os.path.join(PROJECT_DIR, "scripts", "images_temp")
HEADERS_DOWNLOAD = {
    "User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36",
    "Referer": "https://www.regalospublicitarios.com/"
}


def get_org_info():
    result = subprocess.run(
        ["sf", "org", "display", "--json"],
        capture_output=True, text=True, cwd=PROJECT_DIR
    )
    data = json.loads(result.stdout)["result"]
    return data["accessToken"], data["instanceUrl"]


def soql_query(token, instance, query):
    import urllib.parse
    url = f"{instance}/services/data/{API_VERSION}/query/?q={urllib.parse.quote(query)}"
    result = subprocess.run([
        "curl", "-s", url,
        "-H", f"Authorization: Bearer {token}"
    ], capture_output=True, text=True)
    return json.loads(result.stdout)


def download_image(url, filepath):
    cmd = [
        "curl", "-s", "-L", "-o", filepath,
        "-H", f"User-Agent: {HEADERS_DOWNLOAD['User-Agent']}",
        "-H", f"Referer: {HEADERS_DOWNLOAD['Referer']}",
        "-w", "%{http_code}",
        url
    ]
    result = subprocess.run(cmd, capture_output=True, text=True)
    status = result.stdout.strip()
    if status == "200" and os.path.exists(filepath) and os.path.getsize(filepath) > 1000:
        return True
    if os.path.exists(filepath):
        os.remove(filepath)
    return False


def upload_content_version(token, instance, filepath, title):
    filename = os.path.basename(filepath)
    with open(filepath, "rb") as f:
        file_data = base64.b64encode(f.read()).decode("utf-8")

    body = json.dumps({
        "Title": title,
        "PathOnClient": filename,
        "VersionData": file_data,
        "Origin": "C"
    })

    result = subprocess.run([
        "curl", "-s",
        "-X", "POST",
        f"{instance}/services/data/{API_VERSION}/sobjects/ContentVersion",
        "-H", f"Authorization: Bearer {token}",
        "-H", "Content-Type: application/json",
        "-d", body
    ], capture_output=True, text=True)

    resp = json.loads(result.stdout)
    if not resp.get("success"):
        return None, None

    cv_id = resp["id"]
    qr = soql_query(token, instance,
        f"SELECT ContentDocumentId FROM ContentVersion WHERE Id = '{cv_id}'")
    cd_id = qr["records"][0]["ContentDocumentId"]
    return cv_id, cd_id


def create_content_distribution(token, instance, cd_id, name):
    body = json.dumps({
        "ContentVersionId": None,
        "Name": name,
        "PreferencesAllowOriginalDownload": True,
        "PreferencesAllowViewInBrowser": True,
        "ContentDocumentId": cd_id
    })

    qr = soql_query(token, instance,
        f"SELECT Id FROM ContentVersion WHERE ContentDocumentId = '{cd_id}' AND IsLatest = true")
    cv_id = qr["records"][0]["Id"]

    body = json.dumps({
        "ContentVersionId": cv_id,
        "Name": name,
        "PreferencesAllowOriginalDownload": True,
        "PreferencesAllowViewInBrowser": True
    })

    result = subprocess.run([
        "curl", "-s",
        "-X", "POST",
        f"{instance}/services/data/{API_VERSION}/sobjects/ContentDistribution",
        "-H", f"Authorization: Bearer {token}",
        "-H", "Content-Type: application/json",
        "-d", body
    ], capture_output=True, text=True)

    resp = json.loads(result.stdout)
    if not resp.get("success"):
        print(f"    ContentDistribution error: {resp}")
        return None

    dist_id = resp["id"]
    dr = soql_query(token, instance,
        f"SELECT DistributionPublicUrl, ContentDownloadUrl FROM ContentDistribution WHERE Id = '{dist_id}'")
    if dr.get("records"):
        return dr["records"][0].get("ContentDownloadUrl") or dr["records"][0].get("DistributionPublicUrl")
    return None


def update_product_url(token, instance, product_id, new_url):
    body = json.dumps({"DisplayUrl": new_url})
    result = subprocess.run([
        "curl", "-s",
        "-X", "PATCH",
        f"{instance}/services/data/{API_VERSION}/sobjects/Product2/{product_id}",
        "-H", f"Authorization: Bearer {token}",
        "-H", "Content-Type: application/json",
        "-d", body
    ], capture_output=True, text=True)
    return result.stdout.strip() == "" or "204" in str(result.returncode)


def main():
    print("=== Migración de imágenes de productos a Salesforce Files ===\n")

    os.makedirs(IMAGES_DIR, exist_ok=True)

    print("[1/5] Obteniendo credenciales...")
    token, instance = get_org_info()
    print(f"  Org: {instance}\n")

    print("[2/5] Consultando productos con URLs externas...")
    query = ("SELECT Id, Name, ProductCode, DisplayUrl FROM Product2 "
             "WHERE IsActive = true AND DisplayUrl LIKE 'https://www.regalospublicitarios.com%' "
             "ORDER BY Name")
    result = soql_query(token, instance, query)
    products = result.get("records", [])
    print(f"  {len(products)} productos con URLs de regalospublicitarios.com\n")

    if not products:
        print("  No hay productos que migrar.")
        return

    print(f"[3/5] Descargando imágenes...")
    downloaded = []
    for i, p in enumerate(products):
        code = p["ProductCode"]
        name = p["Name"]
        url = p["DisplayUrl"]
        filepath = os.path.join(IMAGES_DIR, f"{code}.jpg")

        print(f"  [{i+1}/{len(products)}] {code} - {name}...", end=" ", flush=True)

        if os.path.exists(filepath) and os.path.getsize(filepath) > 1000:
            print("(cached)")
            downloaded.append((p, filepath))
            continue

        if download_image(url, filepath):
            size_kb = os.path.getsize(filepath) / 1024
            print(f"OK ({size_kb:.0f} KB)")
            downloaded.append((p, filepath))
        else:
            print("SKIP (no disponible)")

    print(f"\n  {len(downloaded)} imágenes descargadas\n")

    print(f"[4/5] Subiendo a Salesforce Files y creando enlaces públicos...")
    updates = []
    for i, (p, filepath) in enumerate(downloaded):
        code = p["ProductCode"]
        name = p["Name"]
        print(f"  [{i+1}/{len(downloaded)}] {code} - {name}...", end=" ", flush=True)

        title = f"Makito {code} - {name}"
        cv_id, cd_id = upload_content_version(token, instance, filepath, title)
        if not cv_id:
            print("ERROR upload")
            continue

        public_url = create_content_distribution(token, instance, cd_id, f"makito_{code}")
        if public_url:
            updates.append((p["Id"], public_url))
            print(f"OK")
        else:
            sf_url = f"/sfc/servlet.shepherd/document/download/{cd_id}"
            updates.append((p["Id"], sf_url))
            print(f"OK (internal URL)")

        if (i + 1) % 10 == 0:
            time.sleep(1)

    print(f"\n  {len(updates)} archivos subidos\n")

    print(f"[5/5] Actualizando DisplayUrl en productos...")
    success_count = 0
    for i, (product_id, new_url) in enumerate(updates):
        update_product_url(token, instance, product_id, new_url)
        success_count += 1
        if (i + 1) % 20 == 0:
            print(f"  ... {i+1}/{len(updates)} actualizados")

    print(f"  {success_count} productos actualizados\n")
    print("=== Migración completada ===")


if __name__ == "__main__":
    main()

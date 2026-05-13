#!/usr/bin/env python3
"""
Generate a Word (.docx) template for Revenue Cloud "Create Proposal"
with Makito branding and OmniDataTransform tokens.

Tokens match the RLM_QuoteProposal format (OmniDataTransform / DataMapper).

Usage:
    python3 scripts/generate_makito_proposal_template.py

Output:
    scripts/Makito_Proposal_Template.docx
"""

import os
from docx import Document
from docx.shared import Inches, Pt, Cm, RGBColor, Emu
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_ALIGN_VERTICAL
from docx.enum.section import WD_ORIENT
from docx.oxml.ns import qn, nsdecls
from docx.oxml import parse_xml
from PIL import Image

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
OUTPUT_PATH = os.path.join(SCRIPT_DIR, "Makito_Proposal_Template.docx")
LOGO_PATH = os.path.join(
    os.path.expanduser("~"),
    ".cursor/projects/Users-mgalnaresmilano-Desktop-Cursor-ia-Makito/assets",
    "Captura_de_pantalla_2026-04-13_a_las_20.58.23-b1028502-ee07-49b8-8c28-3f51ba9704ca.png",
)

# ── Makito Brand Colors ──────────────────────────────────────────────
NAVY      = RGBColor(0x2D, 0x33, 0x3F)   # Dark charcoal-navy header
GOLD      = RGBColor(0xD4, 0xA8, 0x2F)   # Gold accent
WHITE     = RGBColor(0xFF, 0xFF, 0xFF)
LIGHT_BG  = RGBColor(0xF5, 0xF5, 0xF0)   # Warm light gray for alternating rows
TEXT_DARK = RGBColor(0x33, 0x33, 0x33)
TEXT_MID  = RGBColor(0x66, 0x66, 0x66)


def set_cell_shading(cell, color_hex: str):
    shading = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{color_hex}"/>')
    cell._tc.get_or_add_tcPr().append(shading)


def set_cell_border(cell, **kwargs):
    tc = cell._tc
    tcPr = tc.get_or_add_tcPr()
    tcBorders = tcPr.find(qn("w:tcBorders"))
    if tcBorders is None:
        tcBorders = parse_xml(f"<w:tcBorders {nsdecls('w')}/>")
        tcPr.append(tcBorders)
    for edge, val in kwargs.items():
        element = tcBorders.find(qn(f"w:{edge}"))
        if element is None:
            element = parse_xml(
                f'<w:{edge} {nsdecls("w")} w:val="{val.get("val","single")}" '
                f'w:sz="{val.get("sz","4")}" w:space="0" '
                f'w:color="{val.get("color","000000")}"/>'
            )
            tcBorders.append(element)


def set_row_height(row, height_cm):
    tr = row._tr
    trPr = tr.get_or_add_trPr()
    trHeight = parse_xml(
        f'<w:trHeight {nsdecls("w")} w:val="{int(height_cm * 567)}" w:hRule="atLeast"/>'
    )
    trPr.append(trHeight)


def add_paragraph(doc, text, font_name="Calibri", size=11, color=TEXT_DARK,
                  bold=False, alignment=WD_ALIGN_PARAGRAPH.LEFT, space_after=6,
                  space_before=0):
    p = doc.add_paragraph()
    p.alignment = alignment
    pf = p.paragraph_format
    pf.space_after = Pt(space_after)
    pf.space_before = Pt(space_before)
    run = p.add_run(text)
    run.font.name = font_name
    run.font.size = Pt(size)
    run.font.color.rgb = color
    run.bold = bold
    return p


def add_run_to_para(para, text, font_name="Calibri", size=11, color=TEXT_DARK,
                    bold=False):
    run = para.add_run(text)
    run.font.name = font_name
    run.font.size = Pt(size)
    run.font.color.rgb = color
    run.bold = bold
    return run


def style_cell_text(cell, text, font_name="Calibri", size=10, color=TEXT_DARK,
                    bold=False, alignment=WD_ALIGN_PARAGRAPH.LEFT):
    cell.text = ""
    p = cell.paragraphs[0]
    p.alignment = alignment
    run = p.add_run(text)
    run.font.name = font_name
    run.font.size = Pt(size)
    run.font.color.rgb = color
    run.bold = bold
    p.paragraph_format.space_before = Pt(2)
    p.paragraph_format.space_after = Pt(2)


def add_gold_rule(doc, width_inches=6.5):
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.LEFT
    p.paragraph_format.space_before = Pt(0)
    p.paragraph_format.space_after = Pt(8)
    pPr = p._p.get_or_add_pPr()
    pBdr = parse_xml(
        f'<w:pBdr {nsdecls("w")}>'
        f'  <w:bottom w:val="single" w:sz="12" w:space="1" w:color="D4A82F"/>'
        f"</w:pBdr>"
    )
    pPr.append(pBdr)
    return p


def build_document():
    doc = Document()

    # ── Page Setup ────────────────────────────────────────────────────
    section = doc.sections[0]
    section.page_width = Inches(8.27)   # A4
    section.page_height = Inches(11.69)
    section.left_margin = Inches(0.8)
    section.right_margin = Inches(0.8)
    section.top_margin = Inches(0.6)
    section.bottom_margin = Inches(0.6)

    usable_width = section.page_width - section.left_margin - section.right_margin

    # ── Default font style ────────────────────────────────────────────
    style = doc.styles["Normal"]
    style.font.name = "Calibri"
    style.font.size = Pt(10)
    style.font.color.rgb = TEXT_DARK

    # ══════════════════════════════════════════════════════════════════
    # PAGE 1 — HEADER + QUOTE DETAILS + LINE ITEMS
    # ══════════════════════════════════════════════════════════════════

    # ── Dark Navy Header Bar with Logo ────────────────────────────────
    header_table = doc.add_table(rows=1, cols=2)
    header_table.alignment = WD_TABLE_ALIGNMENT.CENTER

    hdr_left = header_table.cell(0, 0)
    hdr_right = header_table.cell(0, 1)

    hdr_left.width = Emu(int(usable_width * 0.5))
    hdr_right.width = Emu(int(usable_width * 0.5))

    set_cell_shading(hdr_left, "2D333F")
    set_cell_shading(hdr_right, "2D333F")

    hdr_left.vertical_alignment = WD_ALIGN_VERTICAL.CENTER
    hdr_right.vertical_alignment = WD_ALIGN_VERTICAL.CENTER
    set_row_height(header_table.rows[0], 2.2)

    if os.path.exists(LOGO_PATH):
        logo_para = hdr_left.paragraphs[0]
        logo_para.alignment = WD_ALIGN_PARAGRAPH.LEFT
        logo_para.paragraph_format.space_before = Pt(8)
        logo_para.paragraph_format.space_after = Pt(8)
        logo_run = logo_para.add_run()
        logo_run.add_picture(LOGO_PATH, width=Inches(1.6))
    else:
        style_cell_text(hdr_left, "makito", "Calibri", 24, WHITE, True,
                        WD_ALIGN_PARAGRAPH.LEFT)

    title_para = hdr_right.paragraphs[0]
    title_para.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    title_para.paragraph_format.space_before = Pt(8)
    title_para.paragraph_format.space_after = Pt(8)
    tr = title_para.add_run("PROPUESTA COMERCIAL")
    tr.font.name = "Calibri"
    tr.font.size = Pt(16)
    tr.font.color.rgb = WHITE
    tr.bold = True

    for cell in header_table.row_cells(0):
        set_cell_border(cell,
            top={"val": "none", "sz": "0", "color": "2D333F"},
            bottom={"val": "single", "sz": "16", "color": "D4A82F"},
            left={"val": "none", "sz": "0", "color": "2D333F"},
            right={"val": "none", "sz": "0", "color": "2D333F"})

    # ── Gold accent line ──────────────────────────────────────────────
    add_gold_rule(doc)

    # ── Quote Info Strip ──────────────────────────────────────────────
    info_table = doc.add_table(rows=1, cols=3)
    info_table.alignment = WD_TABLE_ALIGNMENT.CENTER

    labels = [
        ("Presupuesto Nº", "{{QuoteNumber}}"),
        ("Fecha", "{{CreatedDate}}"),
        ("Válido hasta", "{{ExpirationDate}}"),
    ]
    for i, (label, token) in enumerate(labels):
        cell = info_table.cell(0, i)
        cell.vertical_alignment = WD_ALIGN_VERTICAL.CENTER
        p = cell.paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.paragraph_format.space_before = Pt(4)
        p.paragraph_format.space_after = Pt(4)
        r1 = p.add_run(f"{label}: ")
        r1.font.name = "Calibri"
        r1.font.size = Pt(9)
        r1.font.color.rgb = TEXT_MID
        r2 = p.add_run(token)
        r2.font.name = "Calibri"
        r2.font.size = Pt(10)
        r2.font.color.rgb = NAVY
        r2.bold = True
        set_cell_shading(cell, "F5F5F0")
        set_cell_border(cell,
            top={"val": "single", "sz": "2", "color": "DDDDDD"},
            bottom={"val": "single", "sz": "2", "color": "DDDDDD"},
            left={"val": "single", "sz": "2", "color": "DDDDDD"},
            right={"val": "single", "sz": "2", "color": "DDDDDD"})

    doc.add_paragraph()  # spacer

    # ── Customer / Seller Info (2-column) ─────────────────────────────
    detail_table = doc.add_table(rows=1, cols=2)
    detail_table.alignment = WD_TABLE_ALIGNMENT.CENTER

    # Left column — Seller
    seller = detail_table.cell(0, 0)
    seller.width = Emu(int(usable_width * 0.5))
    sp = seller.paragraphs[0]
    sp.alignment = WD_ALIGN_PARAGRAPH.LEFT
    sp.paragraph_format.space_after = Pt(4)
    rh = sp.add_run("DE:")
    rh.font.name = "Calibri"
    rh.font.size = Pt(8)
    rh.font.color.rgb = GOLD
    rh.bold = True

    for line_text in [
        "{{SellerCompanyName}}",
        "{{SellerStreet}}",
        "{{SellerCity}}, {{SellerState}} {{SellerPostalCode}}",
        "{{SellerCountry}}",
        "{{SellerPhone}} · {{SellerEmail}}",
    ]:
        p = seller.add_paragraph()
        p.paragraph_format.space_before = Pt(1)
        p.paragraph_format.space_after = Pt(1)
        r = p.add_run(line_text)
        r.font.name = "Calibri"
        r.font.size = Pt(9)
        r.font.color.rgb = TEXT_DARK

    # Right column — Buyer
    buyer = detail_table.cell(0, 1)
    buyer.width = Emu(int(usable_width * 0.5))
    bp = buyer.paragraphs[0]
    bp.alignment = WD_ALIGN_PARAGRAPH.LEFT
    bp.paragraph_format.space_after = Pt(4)
    rh2 = bp.add_run("PARA:")
    rh2.font.name = "Calibri"
    rh2.font.size = Pt(8)
    rh2.font.color.rgb = GOLD
    rh2.bold = True

    for line_text in [
        "{{AccountName}}",
        "{{BillingStreet}}",
        "{{BillingCity}}, {{BillingState}} {{BillingPostalCode}}",
    ]:
        p = buyer.add_paragraph()
        p.paragraph_format.space_before = Pt(1)
        p.paragraph_format.space_after = Pt(1)
        r = p.add_run(line_text)
        r.font.name = "Calibri"
        r.font.size = Pt(9)
        r.font.color.rgb = TEXT_DARK

    for cell in detail_table.row_cells(0):
        set_cell_border(cell,
            top={"val": "none", "sz": "0", "color": "FFFFFF"},
            bottom={"val": "none", "sz": "0", "color": "FFFFFF"},
            left={"val": "none", "sz": "0", "color": "FFFFFF"},
            right={"val": "none", "sz": "0", "color": "FFFFFF"})

    doc.add_paragraph()

    # ── Section Title: Line Items ─────────────────────────────────────
    p_title = add_paragraph(doc, "ARTÍCULOS DEL PRESUPUESTO", "Calibri", 11,
                            NAVY, True, WD_ALIGN_PARAGRAPH.LEFT, 2, 4)
    add_gold_rule(doc)

    # ── Quote Line Items Table ────────────────────────────────────────
    col_headers = [
        "DESCRIPCIÓN",
        "CANTIDAD",
        "PRECIO LISTA",
        "DTO. (%)",
        "PRECIO UNIT.",
        "SUBTOTAL",
    ]
    col_widths_pct = [0.30, 0.10, 0.14, 0.10, 0.14, 0.14]

    items_table = doc.add_table(rows=5, cols=6)
    items_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    items_table.autofit = True

    # Header row
    for i, hdr_text in enumerate(col_headers):
        cell = items_table.cell(0, i)
        cell.width = Emu(int(usable_width * col_widths_pct[i]))
        set_cell_shading(cell, "2D333F")
        style_cell_text(cell, hdr_text, "Calibri", 8, WHITE, True,
                        WD_ALIGN_PARAGRAPH.CENTER)
        cell.vertical_alignment = WD_ALIGN_VERTICAL.CENTER
        set_cell_border(cell,
            top={"val": "single", "sz": "2", "color": "2D333F"},
            bottom={"val": "single", "sz": "4", "color": "D4A82F"},
            left={"val": "single", "sz": "1", "color": "3D434F"},
            right={"val": "single", "sz": "1", "color": "3D434F"})

    set_row_height(items_table.rows[0], 0.8)

    def _style_data_row(row_idx, tokens):
        for i, token in enumerate(tokens):
            cell = items_table.cell(row_idx, i)
            align = WD_ALIGN_PARAGRAPH.CENTER if i > 0 else WD_ALIGN_PARAGRAPH.LEFT
            style_cell_text(cell, token, "Calibri", 9, TEXT_DARK, False, align)
            cell.vertical_alignment = WD_ALIGN_VERTICAL.CENTER
            set_cell_border(cell,
                top={"val": "single", "sz": "1", "color": "DDDDDD"},
                bottom={"val": "single", "sz": "1", "color": "DDDDDD"},
                left={"val": "single", "sz": "1", "color": "DDDDDD"},
                right={"val": "single", "sz": "1", "color": "DDDDDD"})

    _style_data_row(1, [
        "{{#Line}}{{ProductName}}",
        "{{Quantity}}", "{{ListPrice}}", "{{Discount}}",
        "{{NetUnitPrice}}", "{{NetTotalPrice}}",
    ])
    _style_data_row(2, [
        "-- {{#CQL}}{{ProductName}}",
        "{{Quantity}}", "{{ListPrice}}", "{{Discount}}",
        "{{NetUnitPrice}}", "{{NetTotalPrice}}",
    ])
    _style_data_row(3, [
        "    -- {{#CQL2}}{{ProductName}}",
        "{{Quantity}}", "{{ListPrice}}", "{{Discount}}",
        "{{NetUnitPrice}}", "{{NetTotalPrice}}{{/CQL2}}{{/CQL}}{{/Line}}",
    ])

    # Total row
    items_table.cell(4, 0).merge(items_table.cell(4, 4))
    merged_label = items_table.cell(4, 0)
    set_cell_shading(merged_label, "F5F5F0")
    style_cell_text(merged_label, "TOTAL PRESUPUESTO", "Calibri", 10, NAVY,
                    True, WD_ALIGN_PARAGRAPH.RIGHT)
    set_cell_border(merged_label,
        top={"val": "single", "sz": "4", "color": "D4A82F"},
        bottom={"val": "single", "sz": "4", "color": "2D333F"},
        left={"val": "single", "sz": "2", "color": "DDDDDD"},
        right={"val": "none", "sz": "0", "color": "FFFFFF"})

    total_val = items_table.cell(4, 5)
    set_cell_shading(total_val, "F5F5F0")
    style_cell_text(total_val, "{{GrandTotal}}", "Calibri", 11, NAVY, True,
                    WD_ALIGN_PARAGRAPH.CENTER)
    total_val.vertical_alignment = WD_ALIGN_VERTICAL.CENTER
    set_cell_border(total_val,
        top={"val": "single", "sz": "4", "color": "D4A82F"},
        bottom={"val": "single", "sz": "4", "color": "2D333F"},
        left={"val": "none", "sz": "0", "color": "FFFFFF"},
        right={"val": "single", "sz": "2", "color": "DDDDDD"})

    doc.add_paragraph()

    # ── Product Catalog Cards (name + description + price) ──────────
    p_cat = add_paragraph(doc, "DETALLE DE PRODUCTOS", "Calibri", 11,
                          NAVY, True, WD_ALIGN_PARAGRAPH.LEFT, 2, 4)
    add_gold_rule(doc)

    card_table = doc.add_table(rows=1, cols=2)
    card_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    card_table.autofit = True

    # Left: product name + description
    desc_cell = card_table.cell(0, 0)
    desc_cell.width = Emu(int(usable_width * 0.72))
    desc_cell.vertical_alignment = WD_ALIGN_VERTICAL.CENTER

    dp = desc_cell.paragraphs[0]
    dp.paragraph_format.space_before = Pt(6)
    dp.paragraph_format.space_after = Pt(2)
    dr_open = dp.add_run("{{#Line}}{{#CQL}}")
    dr_open.font.size = Pt(1)
    dr_open.font.color.rgb = WHITE
    dr_name = dp.add_run("{{ProductName}}")
    dr_name.font.name = "Calibri"
    dr_name.font.size = Pt(10)
    dr_name.font.color.rgb = NAVY
    dr_name.bold = True

    dp2 = desc_cell.add_paragraph()
    dp2.paragraph_format.space_before = Pt(1)
    dp2.paragraph_format.space_after = Pt(6)
    dr_desc = dp2.add_run("{{ProductDescription}}")
    dr_desc.font.name = "Calibri"
    dr_desc.font.size = Pt(8)
    dr_desc.font.color.rgb = TEXT_MID

    # Right: quantity + price
    price_cell = card_table.cell(0, 1)
    price_cell.width = Emu(int(usable_width * 0.28))
    price_cell.vertical_alignment = WD_ALIGN_VERTICAL.CENTER
    pp = price_cell.paragraphs[0]
    pp.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    pp.paragraph_format.space_before = Pt(6)
    pp.paragraph_format.space_after = Pt(2)
    pr1 = pp.add_run("{{Quantity}} uds. × {{NetUnitPrice}}")
    pr1.font.name = "Calibri"
    pr1.font.size = Pt(8)
    pr1.font.color.rgb = TEXT_MID

    pp2 = price_cell.add_paragraph()
    pp2.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    pp2.paragraph_format.space_before = Pt(1)
    pp2.paragraph_format.space_after = Pt(6)
    pr2 = pp2.add_run("{{NetTotalPrice}}{{/CQL}}{{/Line}}")
    pr2.font.name = "Calibri"
    pr2.font.size = Pt(10)
    pr2.font.color.rgb = NAVY
    pr2.bold = True

    for cell in card_table.row_cells(0):
        set_cell_border(cell,
            top={"val": "single", "sz": "1", "color": "EEEEEE"},
            bottom={"val": "single", "sz": "1", "color": "EEEEEE"},
            left={"val": "none", "sz": "0", "color": "FFFFFF"},
            right={"val": "none", "sz": "0", "color": "FFFFFF"})

    doc.add_paragraph()

    # ── Product Documents (optional note) ─────────────────────────────
    p_note = add_paragraph(
        doc,
        "Los documentos de producto adjuntos forman parte integral de esta propuesta.",
        "Calibri", 8, TEXT_MID, False, WD_ALIGN_PARAGRAPH.LEFT, 2, 2,
    )

    # ── Page break ────────────────────────────────────────────────────
    doc.add_page_break()

    # ══════════════════════════════════════════════════════════════════
    # PAGE 2 — TERMS AND CONDITIONS
    # ══════════════════════════════════════════════════════════════════

    # Header bar
    tc_header = doc.add_table(rows=1, cols=1)
    tc_header.alignment = WD_TABLE_ALIGNMENT.CENTER
    tc_cell = tc_header.cell(0, 0)
    set_cell_shading(tc_cell, "2D333F")
    tc_cell.vertical_alignment = WD_ALIGN_VERTICAL.CENTER
    set_row_height(tc_header.rows[0], 1.0)
    p_tc = tc_cell.paragraphs[0]
    p_tc.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_tc.paragraph_format.space_before = Pt(6)
    p_tc.paragraph_format.space_after = Pt(6)
    r_tc = p_tc.add_run("TÉRMINOS Y CONDICIONES")
    r_tc.font.name = "Calibri"
    r_tc.font.size = Pt(14)
    r_tc.font.color.rgb = WHITE
    r_tc.bold = True

    set_cell_border(tc_cell,
        top={"val": "none", "sz": "0", "color": "2D333F"},
        bottom={"val": "single", "sz": "16", "color": "D4A82F"},
        left={"val": "none", "sz": "0", "color": "2D333F"},
        right={"val": "none", "sz": "0", "color": "2D333F"})

    add_gold_rule(doc)

    terms_sections = [
        (
            "ACUERDO GENERAL",
            "Este presupuesto (\"Propuesta\") rige la compra de los productos y/o "
            "servicios detallados en el presente documento. Al aceptar esta propuesta, "
            "usted acepta los términos aquí descritos. Si actúa en nombre de una empresa "
            "u otra entidad legal, usted declara tener la autoridad para vincular a dicha "
            "entidad y sus filiales a estos términos y condiciones.",
        ),
        (
            "DEFINICIONES",
            "\"Afiliado\" significa cualquier entidad que directa o indirectamente "
            "controla, es controlada por, o está bajo control común con la entidad en "
            "cuestión. \"Control\" significa la propiedad o control directo o indirecto de "
            "más del 50% de los intereses con derecho a voto.\n\n"
            "\"Productos\" hace referencia a los artículos promocionales, textiles y "
            "accesorios comercializados por Makito según el catálogo vigente.\n\n"
            "\"Documentación\" hace referencia a las fichas técnicas, catálogos y "
            "materiales de soporte disponibles en makito.es.",
        ),
        (
            "CONDICIONES DE ENTREGA",
            "Los plazos de entrega indicados son estimativos y están sujetos a la "
            "disponibilidad de stock. Makito realizará sus mejores esfuerzos para cumplir "
            "con los plazos acordados. Los gastos de envío se calcularán según las "
            "tarifas vigentes salvo acuerdo previo por escrito.",
        ),
        (
            "CONDICIONES DE PAGO",
            "El pago se realizará según las condiciones acordadas entre las partes. "
            "En caso de impago, Makito se reserva el derecho de suspender entregas "
            "pendientes y aplicar los intereses de demora legalmente establecidos.",
        ),
        (
            "VALIDEZ DE LA PROPUESTA",
            "Esta propuesta tiene una validez de 30 días naturales a partir de la fecha "
            "de emisión, salvo indicación contraria. Los precios están sujetos a "
            "variaciones por cambios en los costes de materias primas o tipos de cambio.",
        ),
        (
            "PROPIEDAD INTELECTUAL",
            "Todas las marcas, logotipos y diseños de Makito son propiedad exclusiva de "
            "Makito S.L. La personalización de productos con logotipos del cliente se "
            "realizará conforme a las especificaciones técnicas proporcionadas.",
        ),
    ]

    for title, body in terms_sections:
        add_paragraph(doc, title, "Calibri", 10, NAVY, True,
                      WD_ALIGN_PARAGRAPH.LEFT, 3, 10)
        add_paragraph(doc, body, "Calibri", 9, TEXT_DARK, False,
                      WD_ALIGN_PARAGRAPH.JUSTIFY, 6, 0)

    # ── Page break ────────────────────────────────────────────────────
    doc.add_page_break()

    # ══════════════════════════════════════════════════════════════════
    # PAGE 3 — THANK YOU + SIGNATURES
    # ══════════════════════════════════════════════════════════════════

    doc.add_paragraph()
    doc.add_paragraph()

    # Thank you banner
    ty_table = doc.add_table(rows=1, cols=1)
    ty_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    ty_cell = ty_table.cell(0, 0)
    set_cell_shading(ty_cell, "2D333F")
    ty_cell.vertical_alignment = WD_ALIGN_VERTICAL.CENTER
    set_row_height(ty_table.rows[0], 1.5)
    p_ty = ty_cell.paragraphs[0]
    p_ty.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_ty.paragraph_format.space_before = Pt(12)
    p_ty.paragraph_format.space_after = Pt(4)
    r_ty = p_ty.add_run("¡GRACIAS POR CONFIAR EN MAKITO!")
    r_ty.font.name = "Calibri"
    r_ty.font.size = Pt(18)
    r_ty.font.color.rgb = GOLD
    r_ty.bold = True

    p_sub = ty_cell.add_paragraph()
    p_sub.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_sub.paragraph_format.space_after = Pt(12)
    r_sub = p_sub.add_run("Líder Europeo en artículos promocionales")
    r_sub.font.name = "Calibri"
    r_sub.font.size = Pt(11)
    r_sub.font.color.rgb = WHITE

    set_cell_border(ty_cell,
        top={"val": "single", "sz": "16", "color": "D4A82F"},
        bottom={"val": "single", "sz": "16", "color": "D4A82F"},
        left={"val": "none", "sz": "0", "color": "2D333F"},
        right={"val": "none", "sz": "0", "color": "2D333F"})

    doc.add_paragraph()
    add_paragraph(doc, "FIRMAS", "Calibri", 12, NAVY, True,
                  WD_ALIGN_PARAGRAPH.LEFT, 2, 12)
    add_gold_rule(doc)

    # Signature table
    sig_table = doc.add_table(rows=4, cols=2)
    sig_table.alignment = WD_TABLE_ALIGNMENT.CENTER

    sig_labels = [
        ("Comprador", "Vendedor"),
        ("Firma: _________________________________", "Firma: _________________________________"),
        ("Nombre: ________________________________", "Nombre: ________________________________"),
        ("Fecha: _________________________________", "Fecha: _________________________________"),
    ]

    for row_idx, (left_text, right_text) in enumerate(sig_labels):
        left_cell = sig_table.cell(row_idx, 0)
        right_cell = sig_table.cell(row_idx, 1)
        left_cell.width = Emu(int(usable_width * 0.5))
        right_cell.width = Emu(int(usable_width * 0.5))

        if row_idx == 0:
            style_cell_text(left_cell, left_text, "Calibri", 10, NAVY, True,
                            WD_ALIGN_PARAGRAPH.LEFT)
            style_cell_text(right_cell, right_text, "Calibri", 10, NAVY, True,
                            WD_ALIGN_PARAGRAPH.LEFT)
        else:
            style_cell_text(left_cell, left_text, "Calibri", 9, TEXT_MID, False,
                            WD_ALIGN_PARAGRAPH.LEFT)
            style_cell_text(right_cell, right_text, "Calibri", 9, TEXT_MID,
                            False, WD_ALIGN_PARAGRAPH.LEFT)

        for cell in (left_cell, right_cell):
            set_cell_border(cell,
                top={"val": "none", "sz": "0", "color": "FFFFFF"},
                bottom={"val": "none", "sz": "0", "color": "FFFFFF"},
                left={"val": "none", "sz": "0", "color": "FFFFFF"},
                right={"val": "none", "sz": "0", "color": "FFFFFF"})

    set_row_height(sig_table.rows[0], 1.0)
    for r in sig_table.rows[1:]:
        set_row_height(r, 0.9)

    # ── Footer info ───────────────────────────────────────────────────
    doc.add_paragraph()
    doc.add_paragraph()

    footer_table = doc.add_table(rows=1, cols=1)
    footer_table.alignment = WD_TABLE_ALIGNMENT.CENTER
    f_cell = footer_table.cell(0, 0)
    set_cell_shading(f_cell, "F5F5F0")
    f_cell.vertical_alignment = WD_ALIGN_VERTICAL.CENTER
    fp = f_cell.paragraphs[0]
    fp.alignment = WD_ALIGN_PARAGRAPH.CENTER
    fp.paragraph_format.space_before = Pt(6)
    fp.paragraph_format.space_after = Pt(6)

    footer_lines = [
        ("Makito — Líder Europeo en Artículos Promocionales", True, 9, NAVY),
        ("Ctra. Huércal Overa s/n · 04640 Pulpí, Almería, España", False, 8, TEXT_MID),
        ("Tel: +34 950 464 791 · www.makito.es", False, 8, TEXT_MID),
    ]
    for i, (text, bold, size, color) in enumerate(footer_lines):
        if i == 0:
            r = fp.add_run(text)
        else:
            fp.add_run("\n")
            r = fp.add_run(text)
        r.font.name = "Calibri"
        r.font.size = Pt(size)
        r.font.color.rgb = color
        r.bold = bold

    set_cell_border(f_cell,
        top={"val": "single", "sz": "8", "color": "D4A82F"},
        bottom={"val": "single", "sz": "2", "color": "DDDDDD"},
        left={"val": "single", "sz": "2", "color": "DDDDDD"},
        right={"val": "single", "sz": "2", "color": "DDDDDD"})

    # ── Save ──────────────────────────────────────────────────────────
    doc.save(OUTPUT_PATH)
    print(f"Template generado: {OUTPUT_PATH}")
    return OUTPUT_PATH


if __name__ == "__main__":
    build_document()

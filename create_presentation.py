#!/usr/bin/env python3
"""
Genera la presentación Revenue Cloud para Makito
basada en el Salesforce Corporate Template 2026.
"""

from pptx import Presentation
from pptx.util import Inches, Pt, Emu
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.enum.shapes import MSO_SHAPE
from copy import deepcopy
import os

TEMPLATE_PATH = "/Users/mgalnaresmilano/Desktop/Oportunidades Revenue Cloud/Contenido transversal a usar!/Salesforce Corporate Template 2026.pptx"
OUTPUT_PATH = "/Users/mgalnaresmilano/Desktop/Makito_Revenue_Cloud_CEO.pptx"

NAVY = RGBColor(0x00, 0x27, 0x75)
BLUE_ACCENT = RGBColor(0x06, 0x6A, 0xFE)
BLUE_MED = RGBColor(0x02, 0x50, 0xD9)
WHITE = RGBColor(0xFF, 0xFF, 0xFF)
LIGHT_GRAY = RGBColor(0xF5, 0xF5, 0xF5)
DARK_TEXT = RGBColor(0x18, 0x18, 0x1B)
SUBTLE_TEXT = RGBColor(0x44, 0x44, 0x44)

FONT_TITLE = "Avant Garde Demi SFDC"
FONT_BODY = "Salesforce Sans"


def delete_all_slides(prs):
    """Remove all existing slides from the presentation."""
    from pptx.oxml.ns import qn
    sldIdLst = prs.part._element.find(qn('p:sldIdLst'))
    if sldIdLst is None:
        return
    for sldId in list(sldIdLst):
        rId = sldId.get(qn('r:id'))
        if rId:
            prs.part.drop_rel(rId)
        sldIdLst.remove(sldId)


def set_text_props(run, font_name, font_size, color, bold=False):
    """Apply font properties to a run."""
    run.font.name = font_name
    run.font.size = Pt(font_size)
    run.font.color.rgb = color
    run.font.bold = bold


def add_text_box(slide, left, top, width, height, text, font_name, font_size, color,
                 bold=False, alignment=PP_ALIGN.LEFT, anchor=MSO_ANCHOR.TOP):
    """Add a text box with styled text to a slide."""
    txBox = slide.shapes.add_textbox(left, top, width, height)
    tf = txBox.text_frame
    tf.word_wrap = True
    tf.auto_size = None

    try:
        txBox.fill.background()
    except:
        pass

    p = tf.paragraphs[0]
    p.alignment = alignment
    run = p.add_run()
    run.text = text
    set_text_props(run, font_name, font_size, color, bold)
    return txBox


def add_multi_text_box(slide, left, top, width, height, items, alignment=PP_ALIGN.LEFT):
    """Add a text box with multiple styled paragraphs."""
    txBox = slide.shapes.add_textbox(left, top, width, height)
    tf = txBox.text_frame
    tf.word_wrap = True
    tf.auto_size = None

    try:
        txBox.fill.background()
    except:
        pass

    for i, item in enumerate(items):
        if i == 0:
            p = tf.paragraphs[0]
        else:
            p = tf.add_paragraph()

        p.alignment = alignment
        p.space_after = Pt(item.get('space_after', 8))
        p.space_before = Pt(item.get('space_before', 0))

        run = p.add_run()
        run.text = item['text']
        set_text_props(
            run,
            item.get('font', FONT_BODY),
            item.get('size', 22),
            item.get('color', NAVY),
            item.get('bold', False)
        )

    return txBox


def add_rounded_rect(slide, left, top, width, height, fill_color):
    """Add a rounded rectangle shape."""
    shape = slide.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, left, top, width, height)
    shape.fill.solid()
    shape.fill.fore_color.rgb = fill_color
    shape.line.fill.background()
    shape.shadow.inherit = False
    return shape


def add_circle(slide, left, top, size, fill_color):
    """Add a circle shape."""
    shape = slide.shapes.add_shape(MSO_SHAPE.OVAL, left, top, size, size)
    shape.fill.solid()
    shape.fill.fore_color.rgb = fill_color
    shape.line.fill.background()
    return shape


def create_presentation():
    prs = Presentation(TEMPLATE_PATH)
    delete_all_slides(prs)

    EMU_INCH = 914400
    SLIDE_W = prs.slide_width
    SLIDE_H = prs.slide_height

    margin_left = int(1.5 * EMU_INCH)
    margin_right = int(1.5 * EMU_INCH)
    content_w = SLIDE_W - margin_left - margin_right

    # =========================================================================
    # SLIDE 1: COVER
    # =========================================================================
    slide = prs.slides.add_slide(prs.slide_layouts[0])
    for ph in slide.placeholders:
        idx = ph.placeholder_format.idx
        if idx == 0:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Revenue Cloud"
            set_text_props(run, FONT_TITLE, 64, WHITE, bold=True)
            p2 = tf.add_paragraph()
            run2 = p2.add_run()
            run2.text = "para Makito"
            set_text_props(run2, FONT_TITLE, 64, WHITE, bold=True)
        elif idx == 1:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Sesión ejecutiva"
            set_text_props(run, FONT_BODY, 28, WHITE)
        elif idx == 2:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Juan Andrés Martínez  |  CEO / COO"
            set_text_props(run, FONT_BODY, 22, WHITE)

    # =========================================================================
    # SLIDE 2: AGENDA
    # =========================================================================
    slide = prs.slides.add_slide(prs.slide_layouts[3])
    for ph in slide.placeholders:
        idx = ph.placeholder_format.idx
        if idx == 0:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Agenda"
            set_text_props(run, FONT_TITLE, 54, NAVY)
        elif idx == 1:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Estructura de la sesión"
            set_text_props(run, FONT_BODY, 28, NAVY)
        elif idx == 2:
            ph.text = ""
        elif idx == 3:
            ph.text = ""

    agenda_items = [
        ("01", "Contexto y situación actual de Makito"),
        ("02", "Motor de Configuración: Catálogo y Precios"),
        ("03", "Productividad Inteligente e IA"),
        ("04", "Agentforce: el agente de ventas con IA"),
        ("05", "Omnicanalidad: Portal B2B Headless"),
        ("06", "Impacto de negocio y próximos pasos"),
    ]

    start_y = int(3.5 * EMU_INCH)
    for i, (num, text) in enumerate(agenda_items):
        row_y = start_y + int(i * 1.1 * EMU_INCH)

        add_text_box(
            slide, int(2.0 * EMU_INCH), row_y,
            int(1.5 * EMU_INCH), int(0.8 * EMU_INCH),
            num, FONT_TITLE, 42, BLUE_MED, bold=True
        )

        add_text_box(
            slide, int(3.8 * EMU_INCH), row_y + int(0.08 * EMU_INCH),
            int(14.0 * EMU_INCH), int(0.8 * EMU_INCH),
            text, FONT_BODY, 28, NAVY
        )

    # =========================================================================
    # SLIDE 3: SEGUE — Contexto Makito
    # =========================================================================
    slide = prs.slides.add_slide(prs.slide_layouts[39])
    for ph in slide.placeholders:
        idx = ph.placeholder_format.idx
        if idx == 0:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Contexto Makito"
            set_text_props(run, FONT_TITLE, 54, WHITE)
        elif idx == 1:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Situación actual y retos de crecimiento"
            set_text_props(run, FONT_BODY, 28, WHITE)

    # =========================================================================
    # SLIDE 4: SITUACIÓN ACTUAL — Los retos de Makito
    # =========================================================================
    slide = prs.slides.add_slide(prs.slide_layouts[3])
    for ph in slide.placeholders:
        idx = ph.placeholder_format.idx
        if idx == 0:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Situación actual"
            set_text_props(run, FONT_TITLE, 54, NAVY)
        elif idx == 1:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Makito necesita escalar de 3.000 a 6.000 pedidos diarios"
            set_text_props(run, FONT_BODY, 24, NAVY)
        elif idx in (2, 3):
            ph.text = ""

    challenges = [
        ("17.000 SKUs", "Catálogo masivo gestionado sin reglas de producto automatizadas"),
        ("60 tarifas activas", "Gestión manual de precios entre Salesforce y SAP"),
        ("103 países", "Complejidad multi-divisa y tipos de cambio variables"),
        ("Limitación de 2 decimales", "Erosión del margen de beneficio en grandes volúmenes"),
    ]

    start_y = int(3.8 * EMU_INCH)
    card_w = int(8.0 * EMU_INCH)
    card_h = int(1.5 * EMU_INCH)
    gap = int(0.3 * EMU_INCH)

    for i, (title, desc) in enumerate(challenges):
        col = i % 2
        row = i // 2
        x = int(2.0 * EMU_INCH) + col * (card_w + gap)
        y = start_y + row * (card_h + gap)

        rect = add_rounded_rect(slide, x, y, card_w, card_h, RGBColor(0xF0, 0xF4, 0xFF))

        add_text_box(
            slide, x + int(0.4 * EMU_INCH), y + int(0.25 * EMU_INCH),
            card_w - int(0.8 * EMU_INCH), int(0.5 * EMU_INCH),
            title, FONT_TITLE, 24, BLUE_MED, bold=True
        )
        add_text_box(
            slide, x + int(0.4 * EMU_INCH), y + int(0.75 * EMU_INCH),
            card_w - int(0.8 * EMU_INCH), int(0.6 * EMU_INCH),
            desc, FONT_BODY, 20, NAVY
        )

    # =========================================================================
    # SLIDE 5: LA PROPUESTA — Revenue Cloud como cerebro comercial
    # =========================================================================
    slide = prs.slides.add_slide(prs.slide_layouts[3])
    for ph in slide.placeholders:
        idx = ph.placeholder_format.idx
        if idx == 0:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "La propuesta"
            set_text_props(run, FONT_TITLE, 54, NAVY)
        elif idx == 1:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Revenue Cloud: el cerebro comercial de Makito"
            set_text_props(run, FONT_BODY, 24, NAVY)
        elif idx in (2, 3):
            ph.text = ""

    pillars = [
        ("Unificar el dato", "Un solo catálogo inteligente con 17.000 SKUs, reglas de producto y precios centralizados."),
        ("Automatizar procesos", "Cascada de precios con 32 decimales, tarifas dinámicas y presupuestos automáticos."),
        ("IA con Agentforce", "Agentes de ventas con IA que ejecutan, no solo responden. Búsqueda semántica, Next Best Action y quoting conversacional."),
    ]

    pillar_w = int(5.2 * EMU_INCH)
    pillar_h = int(3.5 * EMU_INCH)
    start_x = int(2.0 * EMU_INCH)
    start_y = int(4.0 * EMU_INCH)
    gap_x = int(0.4 * EMU_INCH)

    for i, (title, desc) in enumerate(pillars):
        x = start_x + i * (pillar_w + gap_x)

        circle = add_circle(slide, x + int(0.3 * EMU_INCH), start_y + int(0.3 * EMU_INCH),
                           int(0.7 * EMU_INCH), BLUE_ACCENT)

        num_box = add_text_box(
            slide, x + int(0.3 * EMU_INCH), start_y + int(0.38 * EMU_INCH),
            int(0.7 * EMU_INCH), int(0.7 * EMU_INCH),
            str(i + 1), FONT_TITLE, 28, WHITE, bold=True,
            alignment=PP_ALIGN.CENTER
        )

        add_text_box(
            slide, x + int(1.3 * EMU_INCH), start_y + int(0.35 * EMU_INCH),
            pillar_w - int(1.6 * EMU_INCH), int(0.6 * EMU_INCH),
            title, FONT_TITLE, 26, NAVY, bold=True
        )
        add_text_box(
            slide, x + int(0.3 * EMU_INCH), start_y + int(1.3 * EMU_INCH),
            pillar_w - int(0.6 * EMU_INCH), int(2.0 * EMU_INCH),
            desc, FONT_BODY, 20, SUBTLE_TEXT
        )

    # =========================================================================
    # SLIDE 6: SEGUE — Motor de Configuración
    # =========================================================================
    slide = prs.slides.add_slide(prs.slide_layouts[40])
    for ph in slide.placeholders:
        idx = ph.placeholder_format.idx
        if idx == 0:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Motor de\nConfiguración"
            set_text_props(run, FONT_TITLE, 54, WHITE)
        elif idx == 1:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Catálogo y precios inteligentes"
            set_text_props(run, FONT_BODY, 28, WHITE)

    # =========================================================================
    # SLIDE 7: ESCENARIO 1 — Catalog Management
    # =========================================================================
    slide = prs.slides.add_slide(prs.slide_layouts[3])
    for ph in slide.placeholders:
        idx = ph.placeholder_format.idx
        if idx == 0:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Escenario 1"
            set_text_props(run, FONT_TITLE, 54, NAVY)
        elif idx == 1:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Catalog Management — Domando la complejidad"
            set_text_props(run, FONT_BODY, 24, NAVY)
        elif idx in (2, 3):
            ph.text = ""

    add_multi_text_box(
        slide, int(2.0 * EMU_INCH), int(4.0 * EMU_INCH),
        int(7.5 * EMU_INCH), int(6.0 * EMU_INCH),
        [
            {'text': 'Qué veremos en la demo', 'font': FONT_TITLE, 'size': 26, 'color': BLUE_MED, 'bold': True, 'space_after': 16},
            {'text': 'Gestión centralizada de los 17.000 SKUs con reglas de producto que evitan errores de configuración.', 'size': 22, 'color': NAVY, 'space_after': 12},
            {'text': 'Integración con CMS: el comercial visualiza imágenes y atributos técnicos en tiempo real.', 'size': 22, 'color': NAVY, 'space_after': 12},
            {'text': 'Promociones dinámicas (ej. Campaña de Verano) que se activan automáticamente según contexto del cliente o región.', 'size': 22, 'color': NAVY, 'space_after': 12},
        ]
    )

    add_multi_text_box(
        slide, int(10.5 * EMU_INCH), int(4.0 * EMU_INCH),
        int(7.5 * EMU_INCH), int(6.0 * EMU_INCH),
        [
            {'text': 'Valor para Makito', 'font': FONT_TITLE, 'size': 26, 'color': BLUE_MED, 'bold': True, 'space_after': 16},
            {'text': 'Eliminación de errores manuales en la configuración de productos.', 'size': 22, 'color': NAVY, 'space_after': 12},
            {'text': 'Catálogo único como fuente de verdad para todos los canales.', 'size': 22, 'color': NAVY, 'space_after': 12},
            {'text': 'Agilidad comercial: el equipo trabaja con información actualizada sin depender de otros sistemas.', 'size': 22, 'color': NAVY, 'space_after': 12},
        ]
    )

    # =========================================================================
    # SLIDE 8: ESCENARIO 2 — Price Management
    # =========================================================================
    slide = prs.slides.add_slide(prs.slide_layouts[3])
    for ph in slide.placeholders:
        idx = ph.placeholder_format.idx
        if idx == 0:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Escenario 2"
            set_text_props(run, FONT_TITLE, 54, NAVY)
        elif idx == 1:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Price Management — Precisión de margen de 32 decimales"
            set_text_props(run, FONT_BODY, 24, NAVY)
        elif idx in (2, 3):
            ph.text = ""

    add_multi_text_box(
        slide, int(2.0 * EMU_INCH), int(4.0 * EMU_INCH),
        int(7.5 * EMU_INCH), int(6.0 * EMU_INCH),
        [
            {'text': 'Qué veremos en la demo', 'font': FONT_TITLE, 'size': 26, 'color': BLUE_MED, 'bold': True, 'space_after': 16},
            {'text': 'Cascada de Precios (Price Waterfall): visualización completa del cálculo de precio final.', 'size': 22, 'color': NAVY, 'space_after': 12},
            {'text': 'Cálculos de hasta 32 decimales: el redondeo en grandes volúmenes deja de erosionar el beneficio.', 'size': 22, 'color': NAVY, 'space_after': 12},
            {'text': 'Aplicación automática de tarifas VIP, rappels por volumen y tipos de cambio.', 'size': 22, 'color': NAVY, 'space_after': 12},
        ]
    )

    add_multi_text_box(
        slide, int(10.5 * EMU_INCH), int(4.0 * EMU_INCH),
        int(7.5 * EMU_INCH), int(6.0 * EMU_INCH),
        [
            {'text': 'Valor para Makito', 'font': FONT_TITLE, 'size': 26, 'color': BLUE_MED, 'bold': True, 'space_after': 16},
            {'text': 'Protección del margen: cada céntimo cuenta en 6.000 pedidos diarios.', 'size': 22, 'color': NAVY, 'space_after': 12},
            {'text': 'Eliminación de saltos entre Salesforce y SAP para calcular precios.', 'size': 22, 'color': NAVY, 'space_after': 12},
            {'text': 'Control total de las 60 tarifas desde una sola plataforma.', 'size': 22, 'color': NAVY, 'space_after': 12},
        ]
    )

    # =========================================================================
    # SLIDE 9: SEGUE — Productividad Inteligente
    # =========================================================================
    slide = prs.slides.add_slide(prs.slide_layouts[41])
    for ph in slide.placeholders:
        idx = ph.placeholder_format.idx
        if idx == 0:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Productividad\nInteligente"
            set_text_props(run, FONT_TITLE, 54, WHITE)
        elif idx == 1:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Analítica e inteligencia artificial"
            set_text_props(run, FONT_BODY, 28, WHITE)

    # =========================================================================
    # SLIDE 10: ESCENARIO 3 — Home Page Inteligente
    # =========================================================================
    slide = prs.slides.add_slide(prs.slide_layouts[3])
    for ph in slide.placeholders:
        idx = ph.placeholder_format.idx
        if idx == 0:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Escenario 3"
            set_text_props(run, FONT_TITLE, 54, NAVY)
        elif idx == 1:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Home Page Inteligente — Tableau Next"
            set_text_props(run, FONT_BODY, 24, NAVY)
        elif idx in (2, 3):
            ph.text = ""

    add_multi_text_box(
        slide, int(2.0 * EMU_INCH), int(4.0 * EMU_INCH),
        int(15.0 * EMU_INCH), int(6.0 * EMU_INCH),
        [
            {'text': 'Un centro de mando 24/7 para la dirección comercial', 'font': FONT_TITLE, 'size': 26, 'color': BLUE_MED, 'bold': True, 'space_after': 20},
            {'text': 'Dashboard conversacional con KPIs críticos: Pipeline, ratio de aceptación de presupuestos y desviaciones en descuentos.', 'size': 22, 'color': NAVY, 'space_after': 14},
            {'text': 'La IA analiza los datos y genera paneles visuales mediante lenguaje natural.', 'size': 22, 'color': NAVY, 'space_after': 14},
            {'text': 'Toma de decisiones basada en datos en tiempo real, no en intuiciones.', 'size': 22, 'color': NAVY, 'space_after': 14},
        ]
    )

    # =========================================================================
    # SLIDE 11: ESCENARIOS 4 y 5 — IA: Búsqueda Semántica + Next Best Action
    # =========================================================================
    slide = prs.slides.add_slide(prs.slide_layouts[3])
    for ph in slide.placeholders:
        idx = ph.placeholder_format.idx
        if idx == 0:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Escenarios 4 y 5"
            set_text_props(run, FONT_TITLE, 54, NAVY)
        elif idx == 1:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "IA aplicada al proceso comercial"
            set_text_props(run, FONT_BODY, 24, NAVY)
        elif idx in (2, 3):
            ph.text = ""

    # Left: Semantic Search
    rect_l = add_rounded_rect(
        slide, int(2.0 * EMU_INCH), int(4.0 * EMU_INCH),
        int(7.8 * EMU_INCH), int(5.5 * EMU_INCH),
        RGBColor(0xF0, 0xF4, 0xFF)
    )

    add_multi_text_box(
        slide, int(2.4 * EMU_INCH), int(4.3 * EMU_INCH),
        int(7.0 * EMU_INCH), int(5.0 * EMU_INCH),
        [
            {'text': 'Catálogo Inteligente con IA', 'font': FONT_TITLE, 'size': 24, 'color': BLUE_MED, 'bold': True, 'space_after': 14},
            {'text': 'Búsqueda Semántica', 'font': FONT_TITLE, 'size': 20, 'color': NAVY, 'bold': True, 'space_after': 10},
            {'text': 'Si un producto no tiene stock, la IA analiza los 17.000 SKUs y sugiere el producto más similar por atributos.', 'size': 20, 'color': NAVY, 'space_after': 12},
            {'text': 'El comercial añade unidades al instante, evitando que el cliente se vaya a la competencia.', 'size': 20, 'color': NAVY, 'space_after': 8},
        ]
    )

    # Right: Next Best Action
    rect_r = add_rounded_rect(
        slide, int(10.2 * EMU_INCH), int(4.0 * EMU_INCH),
        int(7.8 * EMU_INCH), int(5.5 * EMU_INCH),
        RGBColor(0xF0, 0xF4, 0xFF)
    )

    add_multi_text_box(
        slide, int(10.6 * EMU_INCH), int(4.3 * EMU_INCH),
        int(7.0 * EMU_INCH), int(5.0 * EMU_INCH),
        [
            {'text': 'IA Predictiva', 'font': FONT_TITLE, 'size': 24, 'color': BLUE_MED, 'bold': True, 'space_after': 14},
            {'text': 'Next Best Action', 'font': FONT_TITLE, 'size': 20, 'color': NAVY, 'bold': True, 'space_after': 10},
            {'text': 'Basándose en el historial de ventas global, la IA lanza alertas proactivas de Cross-Sell y Up-Sell.', 'size': 20, 'color': NAVY, 'space_after': 12},
            {'text': '94% de probabilidad de éxito: el comercial aumenta el ticket medio con un solo clic.', 'size': 20, 'color': NAVY, 'space_after': 8},
        ]
    )

    # =========================================================================
    # SLIDE 12: SEGUE — Agentforce
    # =========================================================================
    slide = prs.slides.add_slide(prs.slide_layouts[42])
    for ph in slide.placeholders:
        idx = ph.placeholder_format.idx
        if idx == 0:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Agentforce"
            set_text_props(run, FONT_TITLE, 54, WHITE)
        elif idx == 1:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "El agente de ventas con IA"
            set_text_props(run, FONT_BODY, 28, WHITE)

    # =========================================================================
    # SLIDE 13: ESCENARIO 6 — Configuración Avanzada y Conversational Quoting
    # =========================================================================
    slide = prs.slides.add_slide(prs.slide_layouts[3])
    for ph in slide.placeholders:
        idx = ph.placeholder_format.idx
        if idx == 0:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Escenario 6"
            set_text_props(run, FONT_TITLE, 54, NAVY)
        elif idx == 1:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Configuración Avanzada y Conversational Quoting"
            set_text_props(run, FONT_BODY, 24, NAVY)
        elif idx in (2, 3):
            ph.text = ""

    # Two paths
    add_multi_text_box(
        slide, int(2.0 * EMU_INCH), int(3.8 * EMU_INCH),
        int(7.5 * EMU_INCH), int(6.5 * EMU_INCH),
        [
            {'text': 'Vía 1: Configurador Visual', 'font': FONT_TITLE, 'size': 26, 'color': BLUE_MED, 'bold': True, 'space_after': 16},
            {'text': 'Control total de reglas de volumen y restricciones críticas de forma visual.', 'size': 22, 'color': NAVY, 'space_after': 14},
            {'text': 'El equipo técnico configura las reglas de negocio que protegen el margen.', 'size': 22, 'color': NAVY, 'space_after': 14},
        ]
    )

    add_multi_text_box(
        slide, int(10.5 * EMU_INCH), int(3.8 * EMU_INCH),
        int(7.5 * EMU_INCH), int(6.5 * EMU_INCH),
        [
            {'text': 'Vía 2: Agentforce Revenue Agent', 'font': FONT_TITLE, 'size': 26, 'color': BLUE_MED, 'bold': True, 'space_after': 16},
            {'text': 'El comercial interactúa por chat: "Crea un presupuesto de 500 unidades del pack de bienvenida para IG Promo aplicando tarifa VIP".', 'size': 22, 'color': NAVY, 'space_after': 14},
            {'text': 'El agente ejecuta: consulta stock real, aplica reglas de 32 decimales, genera la Quote formal y la envía por email para firma digital.', 'size': 22, 'color': NAVY, 'space_after': 14},
        ]
    )

    add_text_box(
        slide, int(2.0 * EMU_INCH), int(8.5 * EMU_INCH),
        int(16.0 * EMU_INCH), int(1.0 * EMU_INCH),
        "Agentforce no solo responde: ejecuta. Accede a su caja de herramientas, consulta datos reales y genera documentos formales en segundos.",
        FONT_BODY, 22, BLUE_MED, bold=True
    )

    # =========================================================================
    # SLIDE 14: SEGUE — Omnicanalidad
    # =========================================================================
    slide = prs.slides.add_slide(prs.slide_layouts[39])
    for ph in slide.placeholders:
        idx = ph.placeholder_format.idx
        if idx == 0:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Omnicanalidad"
            set_text_props(run, FONT_TITLE, 54, WHITE)
        elif idx == 1:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Headless Revenue para todos los canales"
            set_text_props(run, FONT_BODY, 28, WHITE)

    # =========================================================================
    # SLIDE 15: ESCENARIO 7 — Portal B2B y Web Makito.es
    # =========================================================================
    slide = prs.slides.add_slide(prs.slide_layouts[3])
    for ph in slide.placeholders:
        idx = ph.placeholder_format.idx
        if idx == 0:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Escenario 7"
            set_text_props(run, FONT_TITLE, 54, NAVY)
        elif idx == 1:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Portal B2B y Web Makito.es — Headless Revenue"
            set_text_props(run, FONT_BODY, 24, NAVY)
        elif idx in (2, 3):
            ph.text = ""

    add_multi_text_box(
        slide, int(2.0 * EMU_INCH), int(4.0 * EMU_INCH),
        int(15.0 * EMU_INCH), int(6.0 * EMU_INCH),
        [
            {'text': 'Toda la inteligencia de Revenue Cloud es Headless', 'font': FONT_TITLE, 'size': 26, 'color': BLUE_MED, 'bold': True, 'space_after': 20},
            {'text': 'El portal web de Makito puede consumir directamente las reglas de negocio de Revenue Cloud.', 'size': 22, 'color': NAVY, 'space_after': 14},
            {'text': 'Un cliente VIP entra en makito.es y ve sus precios específicos y stock real, calculados por Revenue Cloud en tiempo real.', 'size': 22, 'color': NAVY, 'space_after': 14},
            {'text': 'Se mantiene la identidad visual de Makito con toda la potencia de Salesforce por detrás.', 'size': 22, 'color': NAVY, 'space_after': 14},
            {'text': 'Mismas reglas de negocio para todos los canales: web, comercial, portal B2B, agente IA.', 'size': 22, 'color': NAVY, 'space_after': 14},
        ]
    )

    # =========================================================================
    # SLIDE 16: IMPACTO DE NEGOCIO (Stats style)
    # =========================================================================
    slide = prs.slides.add_slide(prs.slide_layouts[3])
    for ph in slide.placeholders:
        idx = ph.placeholder_format.idx
        if idx == 0:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Impacto de negocio"
            set_text_props(run, FONT_TITLE, 54, NAVY)
        elif idx == 1:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Transformación del proceso comercial de Makito"
            set_text_props(run, FONT_BODY, 24, NAVY)
        elif idx in (2, 3):
            ph.text = ""

    stats = [
        ("x2", "Capacidad de pedidos", "De 3.000 a 6.000 pedidos diarios con el mismo equipo"),
        ("32", "Decimales de precisión", "Protección del margen en cada operación a escala global"),
        ("17K", "SKUs centralizados", "Catálogo inteligente con reglas de producto automatizadas"),
        ("60", "Tarifas unificadas", "Gestión desde una sola plataforma, sin saltar entre sistemas"),
    ]

    stat_w = int(3.9 * EMU_INCH)
    stat_h = int(4.5 * EMU_INCH)
    start_x = int(1.5 * EMU_INCH)
    start_y = int(4.0 * EMU_INCH)
    gap = int(0.35 * EMU_INCH)

    for i, (num, title, desc) in enumerate(stats):
        x = start_x + i * (stat_w + gap)

        add_text_box(
            slide, x, start_y,
            stat_w, int(1.2 * EMU_INCH),
            num, FONT_TITLE, 60, BLUE_ACCENT, bold=True,
            alignment=PP_ALIGN.CENTER
        )

        add_text_box(
            slide, x, start_y + int(1.4 * EMU_INCH),
            stat_w, int(0.8 * EMU_INCH),
            title, FONT_TITLE, 22, NAVY, bold=True,
            alignment=PP_ALIGN.CENTER
        )

        add_text_box(
            slide, x + int(0.2 * EMU_INCH), start_y + int(2.3 * EMU_INCH),
            stat_w - int(0.4 * EMU_INCH), int(1.5 * EMU_INCH),
            desc, FONT_BODY, 18, SUBTLE_TEXT,
            alignment=PP_ALIGN.CENTER
        )

    # =========================================================================
    # SLIDE 17: PRÓXIMOS PASOS
    # =========================================================================
    slide = prs.slides.add_slide(prs.slide_layouts[3])
    for ph in slide.placeholders:
        idx = ph.placeholder_format.idx
        if idx == 0:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Próximos pasos"
            set_text_props(run, FONT_TITLE, 54, NAVY)
        elif idx == 1:
            ph.text = ""
            tf = ph.text_frame
            p = tf.paragraphs[0]
            run = p.add_run()
            run.text = "Ruta de implementación"
            set_text_props(run, FONT_BODY, 24, NAVY)
        elif idx in (2, 3):
            ph.text = ""

    steps = [
        ("01", "Deep Dive técnico", "Sesión de 2 horas para mapear las 60 tarifas actuales en la arquitectura de Revenue Cloud."),
        ("02", "Prueba de concepto", "Configuración de un flujo completo con un subconjunto de productos y tarifas representativas."),
        ("03", "Plan de despliegue", "Definición del roadmap de implementación por fases con métricas de éxito."),
    ]

    start_y = int(4.0 * EMU_INCH)
    step_h = int(1.8 * EMU_INCH)
    gap = int(0.3 * EMU_INCH)

    for i, (num, title, desc) in enumerate(steps):
        y = start_y + i * (step_h + gap)

        circle = add_circle(slide, int(2.0 * EMU_INCH), y + int(0.15 * EMU_INCH), int(0.9 * EMU_INCH), BLUE_ACCENT)
        add_text_box(
            slide, int(2.0 * EMU_INCH), y + int(0.2 * EMU_INCH),
            int(0.9 * EMU_INCH), int(0.9 * EMU_INCH),
            num, FONT_TITLE, 32, WHITE, bold=True,
            alignment=PP_ALIGN.CENTER
        )

        add_text_box(
            slide, int(3.3 * EMU_INCH), y + int(0.1 * EMU_INCH),
            int(14.0 * EMU_INCH), int(0.6 * EMU_INCH),
            title, FONT_TITLE, 26, NAVY, bold=True
        )

        add_text_box(
            slide, int(3.3 * EMU_INCH), y + int(0.8 * EMU_INCH),
            int(14.0 * EMU_INCH), int(0.8 * EMU_INCH),
            desc, FONT_BODY, 22, SUBTLE_TEXT
        )

    # =========================================================================
    # SLIDE 18: THANK YOU (closing slide)
    # =========================================================================
    slide = prs.slides.add_slide(prs.slide_layouts[51])

    add_text_box(
        slide, int(2.0 * EMU_INCH), int(3.5 * EMU_INCH),
        int(16.0 * EMU_INCH), int(2.0 * EMU_INCH),
        "Gracias", FONT_TITLE, 72, WHITE, bold=True,
        alignment=PP_ALIGN.CENTER
    )

    add_multi_text_box(
        slide, int(4.0 * EMU_INCH), int(5.8 * EMU_INCH),
        int(12.0 * EMU_INCH), int(3.0 * EMU_INCH),
        [
            {'text': 'Salesforce Revenue Cloud para Makito', 'font': FONT_BODY, 'size': 28, 'color': WHITE, 'space_after': 14},
            {'text': 'El siguiente paso es el Deep Dive técnico de 2 horas', 'font': FONT_BODY, 'size': 22, 'color': WHITE, 'space_after': 10},
        ],
        alignment=PP_ALIGN.CENTER
    )

    # =========================================================================
    # SAVE
    # =========================================================================
    prs.save(OUTPUT_PATH)
    print(f"Presentación guardada en: {OUTPUT_PATH}")
    print(f"Total de slides: {len(prs.slides)}")


if __name__ == "__main__":
    create_presentation()

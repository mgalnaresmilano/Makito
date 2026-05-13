import { LightningElement, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

const STATUS_COLORS = {
    'Borrador':             { bg: '#e2e8f0', text: '#475569', bar: '#94a3b8' },
    'En Revisión':          { bg: '#dbeafe', text: '#1e40af', bar: '#60a5fa' },
    'Revisión Legal':       { bg: '#e0e7ff', text: '#3730a3', bar: '#818cf8' },
    'Aprobado':             { bg: '#d1fae5', text: '#065f46', bar: '#34d399' },
    'Presentado al Cliente':{ bg: '#fef3c7', text: '#92400e', bar: '#fbbf24' },
    'En Negociación':       { bg: '#fce7f3', text: '#9d174d', bar: '#f472b6' },
    'Pendiente de Firma':   { bg: '#fff7ed', text: '#9a3412', bar: '#fb923c' },
    'Aceptado':             { bg: '#d1fae5', text: '#065f46', bar: '#10b981' },
    'Cerrado Ganado':       { bg: '#bbf7d0', text: '#14532d', bar: '#22c55e' },
    'Cerrado Perdido':      { bg: '#fee2e2', text: '#991b1b', bar: '#f87171' },
    'Rechazado':            { bg: '#fee2e2', text: '#991b1b', bar: '#ef4444' },
    'Expirado':             { bg: '#f3e8ff', text: '#6b21a8', bar: '#a78bfa' },
    'Pendiente Aprobación': { bg: '#e0f2fe', text: '#0c4a6e', bar: '#38bdf8' },
    'Contraoferta':         { bg: '#fdf2f8', text: '#831843', bar: '#ec4899' }
};
const DEFAULT_SC = { bg: '#f1f5f9', text: '#334155', bar: '#94a3b8' };
const POS_COLORS = ['#3b82f6','#8b5cf6','#ec4899','#f59e0b','#10b981','#6366f1','#14b8a6','#ef4444'];
const DISC_COLORS = ['#10b981','#3b82f6','#f59e0b','#f97316','#ef4444','#8b5cf6'];

// ═══════════════════════════════════════════════════════════════
// COMPLETE PERIOD DATASETS — each period tells its own story
// ═══════════════════════════════════════════════════════════════

const DATA = {
    THIS_MONTH: {
        pipeline: 224000, closedWon: 67000, totalQ: 38, accepted: 11, winRate: 38.5,
        avgDays: 11, avgDeal: 4800, avgDisc: 6.2, trend: '+8.3%', trendQ: '+12.1%',
        statuses: [
            { status:'En Negociación',        count:7,  totalValue: 52000 },
            { status:'Presentado al Cliente',  count:6,  totalValue: 41000 },
            { status:'Pendiente de Firma',     count:4,  totalValue: 28000 },
            { status:'Cerrado Ganado',         count:5,  totalValue: 38000 },
            { status:'Aprobado',               count:3,  totalValue: 18000 },
            { status:'En Revisión',            count:4,  totalValue: 15000 },
            { status:'Borrador',               count:5,  totalValue: 12000 },
            { status:'Aceptado',               count:2,  totalValue: 11000 },
            { status:'Contraoferta',           count:1,  totalValue: 6000 },
            { status:'Rechazado',              count:1,  totalValue: 3000 }
        ],
        months: [
            { monthLabel:'Ene 26', monthKey:'e26', quoteCount:27, totalValue:88000,  wonCount:12 },
            { monthLabel:'Feb 26', monthKey:'f26', quoteCount:31, totalValue:107000, wonCount:15 },
            { monthLabel:'Mar 26', monthKey:'m26', quoteCount:35, totalValue:124000, wonCount:18 },
            { monthLabel:'Abr 26', monthKey:'a26', quoteCount:38, totalValue:138000, wonCount:11 }
        ],
        products: [
            { productName:'Bolígrafo Táctil Aluminio',   quoteAppearances:18, totalQuantity:4800,  totalRevenue:12000,  avgDiscount: 4.2 },
            { productName:'Camiseta Adulto Premium',     quoteAppearances:14, totalQuantity:1800,  totalRevenue:25200,  avgDiscount: 5.8 },
            { productName:'Botella Térmica 500ml',       quoteAppearances:12, totalQuantity:2100,  totalRevenue:12600,  avgDiscount: 3.5 },
            { productName:'Gorra Algodón Orgánico',      quoteAppearances:10, totalQuantity:1400,  totalRevenue:9800,   avgDiscount: 2.9 },
            { productName:'Bolsa Tote Reciclada',        quoteAppearances:9,  totalQuantity:3200,  totalRevenue:8000,   avgDiscount: 1.8 },
            { productName:'Mochila Portátil 15"',        quoteAppearances:7,  totalQuantity:420,   totalRevenue:8400,   avgDiscount: 6.1 }
        ],
        packs: [
            { id:'p1', name:'Pack Bienvenida Empleado',  items:'Camiseta + Mochila + Botella + Bolígrafo', sold:22, revenue:4400,  trend:'+28%', trendClass:'trend--positive' },
            { id:'p2', name:'Pack Evento Corporativo',    items:'Gorra + Camiseta + Bolsa Tote + Lanyard', sold:15, revenue:2250,  trend:'+14%', trendClass:'trend--positive' },
            { id:'p3', name:'Pack Executive Gift',        items:'Set Bambú + Paraguas XL + Polo Técnico',  sold:8,  revenue:2400,  trend:'+52%', trendClass:'trend--positive' }
        ],
        upsell: { upsellRev: 28000, crossRev: 16000, upsellRate:'34.1%', crossRate:'22.8%', avgItems:'4.2', repeat:'58%' },
        crossPairs: [
            { id:'cs1', from:'Camiseta', to:'Bolígrafo',  frequency:12, convRate:'81%', barWidth:'width:95%' },
            { id:'cs2', from:'Mochila',  to:'Botella',    frequency:8,  convRate:'74%', barWidth:'width:67%' },
            { id:'cs3', from:'Gorra',    to:'Bolsa Tote', frequency:5,  convRate:'62%', barWidth:'width:42%' }
        ],
        ai: { total:48, rate:'55.2%', revenue: 31000 },
        aiRows: [
            { id:'ai1', type:'Next Best Product',  icon:'utility:sparkle',  rate:'62%', revenue: 14000, barWidth:'width:88%' },
            { id:'ai2', type:'Upsell Sugerido',     icon:'utility:trending', rate:'54%', revenue: 9800,  barWidth:'width:62%' },
            { id:'ai3', type:'Bundle Recomendado',   icon:'utility:package',  rate:'48%', revenue: 5200,  barWidth:'width:33%' },
            { id:'ai4', type:'Descuento Óptimo',     icon:'utility:percent',  rate:'41%', revenue: 2000,  barWidth:'width:13%' }
        ],
        aging: [
            { label:'< 3 días',   count:8,  severity:'fresh' },
            { label:'3-7 días',   count:5,  severity:'fresh' },
            { label:'7-14 días',  count:3,  severity:'normal' },
            { label:'> 14 días',  count:1,  severity:'aging' }
        ],
        agingTotal: 17,
        discBuckets: [
            { label:'Sin dto.',  count:42,  percentage: 35.2 },
            { label:'1-5%',      count:31,  percentage: 26.1 },
            { label:'6-10%',     count:24,  percentage: 20.2 },
            { label:'11-15%',    count:14,  percentage: 11.8 },
            { label:'16-25%',    count:6,   percentage: 5.0 },
            { label:'>25%',      count:2,   percentage: 1.7 }
        ],
        discTypes: [
            { id:'dt1', type:'Volumen (>500 uds)',     avgDiscount:'11.2%', quotes:8,  impact: -9400 },
            { id:'dt2', type:'Cliente Recurrente',      avgDiscount:'7.5%',  quotes:6,  impact: -4500 },
            { id:'dt3', type:'Promoción Temporal',      avgDiscount:'14.8%', quotes:4,  impact: -5900 },
            { id:'dt4', type:'Cierre Rápido (<7 días)', avgDiscount:'5.1%',  quotes:3,  impact: -1500 }
        ],
        reps: [
            { repId:'r1', repName:'María García López',    totalValue:38000, winRate:52.0 },
            { repId:'r2', repName:'Ana Martínez Ruiz',     totalValue:31000, winRate:48.0 },
            { repId:'r3', repName:'Carlos Rodríguez Sanz', totalValue:27000, winRate:41.0 },
            { repId:'r4', repName:'Laura Sánchez Díaz',    totalValue:22000, winRate:44.0 },
            { repId:'r5', repName:'Javier Fernández Gil',  totalValue:18000, winRate:36.0 }
        ],
        quotes: [
            { id:'q1', quoteNumber:'QT-2026-0218', oppName:'Telefónica – Evento Anual',       status:'En Negociación',        totalValue:28500, lineCount:6,  ownerName:'María García',    createdDate:'2026-04-12' },
            { id:'q2', quoteNumber:'QT-2026-0217', oppName:'BBVA – Welcome Pack Nuevos',      status:'Pendiente de Firma',    totalValue:18200, lineCount:4,  ownerName:'Carlos Rodríguez',createdDate:'2026-04-11' },
            { id:'q3', quoteNumber:'QT-2026-0216', oppName:'Iberdrola – Sostenibilidad Q2',   status:'Aceptado',              totalValue:34800, lineCount:8,  ownerName:'Ana Martínez',    createdDate:'2026-04-10' },
            { id:'q4', quoteNumber:'QT-2026-0215', oppName:'Repsol – Campaña Verano',         status:'Presentado al Cliente', totalValue:22100, lineCount:5,  ownerName:'Javier Fernández',createdDate:'2026-04-09' }
        ]
    },

    THIS_QUARTER: {
        pipeline: 624000, closedWon: 248000, totalQ: 108, accepted: 38, winRate: 42.3,
        avgDays: 14, avgDeal: 5700, avgDisc: 8.4, trend: '+23.4%', trendQ: '+18.2%',
        statuses: [
            { status:'Cerrado Ganado',         count:28, totalValue: 186000 },
            { status:'En Negociación',         count:15, totalValue: 118000 },
            { status:'Aceptado',               count:14, totalValue: 82000 },
            { status:'Presentado al Cliente',  count:12, totalValue: 78000 },
            { status:'Pendiente de Firma',     count:9,  totalValue: 54000 },
            { status:'Aprobado',               count:7,  totalValue: 42000 },
            { status:'En Revisión',            count:6,  totalValue: 28000 },
            { status:'Contraoferta',           count:5,  totalValue: 24000 },
            { status:'Pendiente Aprobación',   count:4,  totalValue: 18000 },
            { status:'Borrador',               count:4,  totalValue: 9000 },
            { status:'Rechazado',              count:3,  totalValue: 8000 },
            { status:'Cerrado Perdido',        count:1,  totalValue: 4200 }
        ],
        months: [
            { monthLabel:'Oct 25', monthKey:'o25', quoteCount:26, totalValue:82000,  wonCount:11 },
            { monthLabel:'Nov 25', monthKey:'n25', quoteCount:24, totalValue:78000,  wonCount:10 },
            { monthLabel:'Dic 25', monthKey:'d25', quoteCount:29, totalValue:95000,  wonCount:14 },
            { monthLabel:'Ene 26', monthKey:'e26', quoteCount:27, totalValue:88000,  wonCount:12 },
            { monthLabel:'Feb 26', monthKey:'f26', quoteCount:31, totalValue:107000, wonCount:15 },
            { monthLabel:'Mar 26', monthKey:'m26', quoteCount:35, totalValue:124000, wonCount:18 },
            { monthLabel:'Abr 26', monthKey:'a26', quoteCount:38, totalValue:138000, wonCount:11 }
        ],
        products: [
            { productName:'Camiseta Adulto Premium',     quoteAppearances:42, totalQuantity:6200,  totalRevenue:86800,  avgDiscount: 6.8 },
            { productName:'Bolígrafo Táctil Aluminio',   quoteAppearances:38, totalQuantity:16000, totalRevenue:40000,  avgDiscount: 4.9 },
            { productName:'Mochila Portátil 15"',        quoteAppearances:28, totalQuantity:1900,  totalRevenue:38000,  avgDiscount: 7.8 },
            { productName:'Botella Térmica 500ml',       quoteAppearances:26, totalQuantity:5400,  totalRevenue:32400,  avgDiscount: 5.6 },
            { productName:'Gorra Algodón Orgánico',      quoteAppearances:24, totalQuantity:4100,  totalRevenue:28700,  avgDiscount: 4.1 },
            { productName:'Sudadera Unisex Eco',         quoteAppearances:19, totalQuantity:1400,  totalRevenue:26600,  avgDiscount: 8.7 },
            { productName:'Bolsa Tote Reciclada',        quoteAppearances:18, totalQuantity:7800,  totalRevenue:19500,  avgDiscount: 2.9 },
            { productName:'Set Escritorio Bambú',        quoteAppearances:14, totalQuantity:980,   totalRevenue:16660,  avgDiscount: 6.2 }
        ],
        packs: [
            { id:'p1', name:'Pack Bienvenida Empleado',  items:'Camiseta + Mochila + Botella + Bolígrafo', sold:62, revenue:12400, trend:'+32%', trendClass:'trend--positive' },
            { id:'p2', name:'Pack Executive Gift',        items:'Set Bambú + Paraguas XL + Polo Técnico',  sold:34, revenue:10200, trend:'+45%', trendClass:'trend--positive' },
            { id:'p3', name:'Pack Evento Corporativo',    items:'Gorra + Camiseta + Bolsa Tote + Lanyard', sold:41, revenue:6150,  trend:'+18%', trendClass:'trend--positive' },
            { id:'p4', name:'Pack Escolar Solidario',     items:'Mochila + Set Escritura + Botella',        sold:22, revenue:3300,  trend:'+9%',  trendClass:'trend--positive' }
        ],
        upsell: { upsellRev: 78000, crossRev: 48000, upsellRate:'36.5%', crossRate:'25.1%', avgItems:'4.5', repeat:'60%' },
        crossPairs: [
            { id:'cs1', from:'Camiseta Adulto', to:'Bolígrafo Táctil',  frequency:34, convRate:'78%', barWidth:'width:95%' },
            { id:'cs2', from:'Mochila Portátil', to:'Botella Térmica',  frequency:24, convRate:'71%', barWidth:'width:71%' },
            { id:'cs3', from:'Gorra Algodón',    to:'Camiseta Adulto',  frequency:18, convRate:'64%', barWidth:'width:53%' },
            { id:'cs4', from:'Sudadera Unisex',  to:'Polo Técnico',     frequency:11, convRate:'56%', barWidth:'width:32%' },
            { id:'cs5', from:'Set Bambú',         to:'Paraguas XL',     frequency:7,  convRate:'48%', barWidth:'width:21%' }
        ],
        ai: { total:152, rate:'57.8%', revenue: 112000 },
        aiRows: [
            { id:'ai1', type:'Next Best Product',  icon:'utility:sparkle',  rate:'64%', revenue: 52000, barWidth:'width:90%' },
            { id:'ai2', type:'Upsell Sugerido',     icon:'utility:trending', rate:'57%', revenue: 34000, barWidth:'width:59%' },
            { id:'ai3', type:'Bundle Recomendado',   icon:'utility:package',  rate:'55%', revenue: 16000, barWidth:'width:28%' },
            { id:'ai4', type:'Descuento Óptimo',     icon:'utility:percent',  rate:'44%', revenue: 7000,  barWidth:'width:12%' },
            { id:'ai5', type:'Reactivación Cliente', icon:'utility:rotate',   rate:'36%', revenue: 3000,  barWidth:'width:5%' }
        ],
        aging: [
            { label:'< 3 días',   count:12, severity:'fresh' },
            { label:'3-7 días',   count:9,  severity:'fresh' },
            { label:'7-14 días',  count:7,  severity:'normal' },
            { label:'15-21 días', count:5,  severity:'normal' },
            { label:'22-30 días', count:3,  severity:'aging' },
            { label:'> 30 días',  count:2,  severity:'stale' }
        ],
        agingTotal: 38,
        discBuckets: [
            { label:'Sin dto.',  count:148, percentage: 28.5 },
            { label:'1-5%',      count:136, percentage: 26.2 },
            { label:'6-10%',     count:106, percentage: 20.5 },
            { label:'11-15%',    count:70,  percentage: 13.5 },
            { label:'16-25%',    count:42,  percentage: 8.1 },
            { label:'>25%',      count:17,  percentage: 3.2 }
        ],
        discTypes: [
            { id:'dt1', type:'Volumen (>500 uds)',       avgDiscount:'12.4%', quotes:28, impact: -35000 },
            { id:'dt2', type:'Cliente Recurrente',        avgDiscount:'8.7%',  quotes:22, impact: -19000 },
            { id:'dt3', type:'Promoción Temporal',        avgDiscount:'15.2%', quotes:16, impact: -24000 },
            { id:'dt4', type:'Pack Promocional',          avgDiscount:'18.5%', quotes:11, impact: -20000 },
            { id:'dt5', type:'Cierre Rápido (<7 días)',   avgDiscount:'6.3%',  quotes:9,  impact: -5700 },
            { id:'dt6', type:'Negociación Especial',      avgDiscount:'22.1%', quotes:3,  impact: -6600 }
        ],
        reps: [
            { repId:'r1', repName:'María García López',    totalValue:98000,  winRate:50.0 },
            { repId:'r2', repName:'Carlos Rodríguez Sanz', totalValue:82000,  winRate:45.7 },
            { repId:'r3', repName:'Ana Martínez Ruiz',     totalValue:71000,  winRate:48.2 },
            { repId:'r4', repName:'Javier Fernández Gil',  totalValue:58000,  winRate:39.3 },
            { repId:'r5', repName:'Laura Sánchez Díaz',    totalValue:51000,  winRate:42.0 },
            { repId:'r6', repName:'Pedro Navarro Ruiz',    totalValue:42000,  winRate:37.5 }
        ],
        quotes: [
            { id:'q1',  quoteNumber:'QT-2026-0218', oppName:'Telefónica – Evento Anual',       status:'En Negociación',        totalValue:28500, lineCount:6,  ownerName:'María García',    createdDate:'2026-04-12' },
            { id:'q2',  quoteNumber:'QT-2026-0217', oppName:'BBVA – Welcome Pack Nuevos',      status:'Pendiente de Firma',    totalValue:18200, lineCount:4,  ownerName:'Carlos Rodríguez',createdDate:'2026-04-11' },
            { id:'q3',  quoteNumber:'QT-2026-0216', oppName:'Iberdrola – Sostenibilidad Q2',   status:'Aceptado',              totalValue:34800, lineCount:8,  ownerName:'Ana Martínez',    createdDate:'2026-04-10' },
            { id:'q4',  quoteNumber:'QT-2026-0215', oppName:'Repsol – Campaña Verano',         status:'Presentado al Cliente', totalValue:22100, lineCount:5,  ownerName:'Javier Fernández',createdDate:'2026-04-09' },
            { id:'q5',  quoteNumber:'QT-2026-0214', oppName:'Mapfre – Merchandising Oficinas', status:'Aprobado',              totalValue:15600, lineCount:7,  ownerName:'Laura Sánchez',   createdDate:'2026-04-08' },
            { id:'q6',  quoteNumber:'QT-2026-0213', oppName:'Caixabank – Feria Empleo',        status:'Cerrado Ganado',        totalValue:41200, lineCount:9,  ownerName:'María García',    createdDate:'2026-04-07' },
            { id:'q7',  quoteNumber:'QT-2026-0212', oppName:'Inditex – Onboarding Pack',       status:'En Revisión',           totalValue:52000, lineCount:12, ownerName:'Pedro Navarro',   createdDate:'2026-04-06' },
            { id:'q8',  quoteNumber:'QT-2026-0211', oppName:'Acciona – RSC Campaña',           status:'Contraoferta',          totalValue:19800, lineCount:5,  ownerName:'Ana Martínez',    createdDate:'2026-03-22' }
        ]
    },

    THIS_YEAR: {
        pipeline: 1024000, closedWon: 412000, totalQ: 186, accepted: 62, winRate: 44.1,
        avgDays: 16, avgDeal: 6100, avgDisc: 9.1, trend: '+31.7%', trendQ: '+26.5%',
        statuses: [
            { status:'Cerrado Ganado',         count:62, totalValue: 412000 },
            { status:'Aceptado',               count:24, totalValue: 148000 },
            { status:'En Negociación',         count:18, totalValue: 162000 },
            { status:'Presentado al Cliente',  count:16, totalValue: 112000 },
            { status:'Pendiente de Firma',     count:12, totalValue: 78000 },
            { status:'Aprobado',               count:10, totalValue: 68000 },
            { status:'En Revisión',            count:9,  totalValue: 52000 },
            { status:'Contraoferta',           count:7,  totalValue: 41000 },
            { status:'Pendiente Aprobación',   count:6,  totalValue: 32000 },
            { status:'Revisión Legal',         count:4,  totalValue: 24000 },
            { status:'Borrador',               count:7,  totalValue: 16000 },
            { status:'Rechazado',              count:5,  totalValue: 15000 },
            { status:'Cerrado Perdido',        count:3,  totalValue: 9800 },
            { status:'Expirado',               count:3,  totalValue: 7200 }
        ],
        months: [
            { monthLabel:'May 25', monthKey:'m25', quoteCount:18, totalValue:55000,  wonCount:7 },
            { monthLabel:'Jun 25', monthKey:'j25', quoteCount:16, totalValue:48000,  wonCount:6 },
            { monthLabel:'Jul 25', monthKey:'jl',  quoteCount:21, totalValue:63000,  wonCount:9 },
            { monthLabel:'Ago 25', monthKey:'ag',  quoteCount:23, totalValue:71000,  wonCount:8 },
            { monthLabel:'Sep 25', monthKey:'s25', quoteCount:19, totalValue:58000,  wonCount:7 },
            { monthLabel:'Oct 25', monthKey:'o25', quoteCount:26, totalValue:82000,  wonCount:11 },
            { monthLabel:'Nov 25', monthKey:'n25', quoteCount:24, totalValue:78000,  wonCount:10 },
            { monthLabel:'Dic 25', monthKey:'d25', quoteCount:29, totalValue:95000,  wonCount:14 },
            { monthLabel:'Ene 26', monthKey:'e26', quoteCount:27, totalValue:88000,  wonCount:12 },
            { monthLabel:'Feb 26', monthKey:'f26', quoteCount:31, totalValue:107000, wonCount:15 },
            { monthLabel:'Mar 26', monthKey:'m26', quoteCount:35, totalValue:124000, wonCount:18 },
            { monthLabel:'Abr 26', monthKey:'a26', quoteCount:38, totalValue:138000, wonCount:11 }
        ],
        products: [
            { productName:'Camiseta Adulto Premium',     quoteAppearances:78, totalQuantity:12100, totalRevenue:169400, avgDiscount: 7.1 },
            { productName:'Bolígrafo Táctil Aluminio',   quoteAppearances:68, totalQuantity:32000, totalRevenue:80000,  avgDiscount: 5.0 },
            { productName:'Mochila Portátil 15"',        quoteAppearances:48, totalQuantity:3600,  totalRevenue:72000,  avgDiscount: 8.2 },
            { productName:'Botella Térmica 500ml',       quoteAppearances:46, totalQuantity:10800, totalRevenue:64800,  avgDiscount: 6.0 },
            { productName:'Sudadera Unisex Eco',         quoteAppearances:38, totalQuantity:2800,  totalRevenue:53200,  avgDiscount: 9.0 },
            { productName:'Gorra Algodón Orgánico',      quoteAppearances:42, totalQuantity:8200,  totalRevenue:57400,  avgDiscount: 4.5 },
            { productName:'Bolsa Tote Reciclada',        quoteAppearances:34, totalQuantity:16000, totalRevenue:40000,  avgDiscount: 3.0 },
            { productName:'Paraguas Automático XL',      quoteAppearances:30, totalQuantity:2900,  totalRevenue:37700,  avgDiscount: 5.4 },
            { productName:'Set Escritorio Bambú',        quoteAppearances:27, totalQuantity:2100,  totalRevenue:35700,  avgDiscount: 6.7 },
            { productName:'Polo Técnico Dry-Fit',        quoteAppearances:24, totalQuantity:4200,  totalRevenue:33600,  avgDiscount: 7.5 }
        ],
        packs: [
            { id:'p1', name:'Pack Bienvenida Empleado',  items:'Camiseta + Mochila + Botella + Bolígrafo', sold:118, revenue:23600, trend:'+30%', trendClass:'trend--positive' },
            { id:'p2', name:'Pack Executive Gift',        items:'Set Bambú + Paraguas XL + Polo Técnico',  sold:58,  revenue:17400, trend:'+42%', trendClass:'trend--positive' },
            { id:'p3', name:'Pack Evento Corporativo',    items:'Gorra + Camiseta + Bolsa Tote + Lanyard', sold:82,  revenue:12300, trend:'+16%', trendClass:'trend--positive' },
            { id:'p4', name:'Pack Escolar Solidario',     items:'Mochila + Set Escritura + Botella',        sold:46,  revenue:6900,  trend:'+11%', trendClass:'trend--positive' },
            { id:'p5', name:'Pack Verano',                items:'Gorra + Botella + Abanico + Bolsa Playa', sold:34,  revenue:4420,  trend:'Nuevo', trendClass:'trend--neutral' }
        ],
        upsell: { upsellRev: 132000, crossRev: 82000, upsellRate:'37.4%', crossRate:'26.8%', avgItems:'4.6', repeat:'61%' },
        crossPairs: [
            { id:'cs1', from:'Camiseta Adulto', to:'Bolígrafo Táctil',  frequency:58, convRate:'77%', barWidth:'width:95%' },
            { id:'cs2', from:'Mochila Portátil', to:'Botella Térmica',  frequency:44, convRate:'71%', barWidth:'width:76%' },
            { id:'cs3', from:'Gorra Algodón',    to:'Camiseta Adulto',  frequency:36, convRate:'64%', barWidth:'width:62%' },
            { id:'cs4', from:'Sudadera Unisex',  to:'Polo Técnico',     frequency:26, convRate:'57%', barWidth:'width:45%' },
            { id:'cs5', from:'Set Bambú',         to:'Paraguas XL',     frequency:18, convRate:'51%', barWidth:'width:31%' },
            { id:'cs6', from:'Bolsa Tote',        to:'Gorra Algodón',   frequency:14, convRate:'44%', barWidth:'width:24%' }
        ],
        ai: { total:268, rate:'58.9%', revenue: 198000 },
        aiRows: [
            { id:'ai1', type:'Next Best Product',  icon:'utility:sparkle',  rate:'65%', revenue: 86000,  barWidth:'width:90%' },
            { id:'ai2', type:'Upsell Sugerido',     icon:'utility:trending', rate:'58%', revenue: 62000,  barWidth:'width:65%' },
            { id:'ai3', type:'Bundle Recomendado',   icon:'utility:package',  rate:'59%', revenue: 32000,  barWidth:'width:34%' },
            { id:'ai4', type:'Descuento Óptimo',     icon:'utility:percent',  rate:'46%', revenue: 14000,  barWidth:'width:15%' },
            { id:'ai5', type:'Reactivación Cliente', icon:'utility:rotate',   rate:'37%', revenue: 4000,   barWidth:'width:4%' }
        ],
        aging: [
            { label:'< 3 días',   count:15, severity:'fresh' },
            { label:'3-7 días',   count:12, severity:'fresh' },
            { label:'7-14 días',  count:9,  severity:'normal' },
            { label:'15-21 días', count:7,  severity:'normal' },
            { label:'22-30 días', count:4,  severity:'aging' },
            { label:'31-45 días', count:3,  severity:'aging' },
            { label:'> 45 días',  count:2,  severity:'stale' }
        ],
        agingTotal: 52,
        discBuckets: [
            { label:'Sin dto.',  count:264, percentage: 28.8 },
            { label:'1-5%',      count:242, percentage: 26.4 },
            { label:'6-10%',     count:188, percentage: 20.5 },
            { label:'11-15%',    count:120, percentage: 13.1 },
            { label:'16-25%',    count:72,  percentage: 7.9 },
            { label:'>25%',      count:30,  percentage: 3.3 }
        ],
        discTypes: [
            { id:'dt1', type:'Volumen (>500 uds)',       avgDiscount:'12.2%', quotes:56, impact: -68000 },
            { id:'dt2', type:'Promoción Temporal',        avgDiscount:'15.0%', quotes:32, impact: -48000 },
            { id:'dt3', type:'Cliente Recurrente',        avgDiscount:'8.5%',  quotes:46, impact: -39000 },
            { id:'dt4', type:'Pack Promocional',          avgDiscount:'18.2%', quotes:24, impact: -44000 },
            { id:'dt5', type:'Cierre Rápido (<7 días)',   avgDiscount:'6.1%',  quotes:18, impact: -11000 },
            { id:'dt6', type:'Negociación Especial',      avgDiscount:'21.8%', quotes:6,  impact: -13000 }
        ],
        reps: [
            { repId:'r1', repName:'María García López',    totalValue:162000, winRate:51.0 },
            { repId:'r2', repName:'Carlos Rodríguez Sanz', totalValue:138000, winRate:46.0 },
            { repId:'r3', repName:'Ana Martínez Ruiz',     totalValue:118000, winRate:47.5 },
            { repId:'r4', repName:'Javier Fernández Gil',  totalValue:96000,  winRate:40.0 },
            { repId:'r5', repName:'Laura Sánchez Díaz',    totalValue:84000,  winRate:41.0 },
            { repId:'r6', repName:'Pedro Navarro Ruiz',    totalValue:72000,  winRate:37.0 },
            { repId:'r7', repName:'Elena Torres Vega',     totalValue:62000,  winRate:36.0 },
            { repId:'r8', repName:'Miguel López Castro',   totalValue:51000,  winRate:34.0 }
        ],
        quotes: [
            { id:'q1',  quoteNumber:'QT-2026-0218', oppName:'Telefónica – Evento Anual',           status:'En Negociación',        totalValue:28500, lineCount:6,  ownerName:'María García',    createdDate:'2026-04-12' },
            { id:'q2',  quoteNumber:'QT-2026-0217', oppName:'BBVA – Welcome Pack Nuevos',          status:'Pendiente de Firma',    totalValue:18200, lineCount:4,  ownerName:'Carlos Rodríguez',createdDate:'2026-04-11' },
            { id:'q3',  quoteNumber:'QT-2026-0216', oppName:'Iberdrola – Sostenibilidad Q2',       status:'Aceptado',              totalValue:34800, lineCount:8,  ownerName:'Ana Martínez',    createdDate:'2026-04-10' },
            { id:'q4',  quoteNumber:'QT-2026-0215', oppName:'Repsol – Campaña Verano',             status:'Presentado al Cliente', totalValue:22100, lineCount:5,  ownerName:'Javier Fernández',createdDate:'2026-04-09' },
            { id:'q5',  quoteNumber:'QT-2026-0214', oppName:'Mapfre – Merchandising Oficinas',     status:'Aprobado',              totalValue:15600, lineCount:7,  ownerName:'Laura Sánchez',   createdDate:'2026-04-08' },
            { id:'q6',  quoteNumber:'QT-2026-0213', oppName:'Caixabank – Feria Empleo',            status:'Cerrado Ganado',        totalValue:41200, lineCount:9,  ownerName:'María García',    createdDate:'2026-04-07' },
            { id:'q7',  quoteNumber:'QT-2026-0212', oppName:'Inditex – Onboarding Pack',           status:'En Revisión',           totalValue:52000, lineCount:12, ownerName:'Pedro Navarro',   createdDate:'2026-03-15' },
            { id:'q8',  quoteNumber:'QT-2026-0211', oppName:'Acciona – RSC Campaña',               status:'Contraoferta',          totalValue:19800, lineCount:5,  ownerName:'Elena Torres',    createdDate:'2026-03-08' },
            { id:'q9',  quoteNumber:'QT-2026-0210', oppName:'Santander – Día del Cliente',         status:'Cerrado Ganado',        totalValue:27300, lineCount:6,  ownerName:'Carlos Rodríguez',createdDate:'2026-02-20' },
            { id:'q10', quoteNumber:'QT-2026-0209', oppName:'Endesa – Pack Executive',             status:'Aceptado',              totalValue:31500, lineCount:4,  ownerName:'Ana Martínez',    createdDate:'2026-02-14' },
            { id:'q11', quoteNumber:'QT-2026-0208', oppName:'Ferrovial – Safety Week',             status:'Rechazado',             totalValue:8900,  lineCount:3,  ownerName:'Javier Fernández',createdDate:'2026-01-28' },
            { id:'q12', quoteNumber:'QT-2026-0207', oppName:'Naturgy – Puertas Abiertas',          status:'Cerrado Ganado',        totalValue:14200, lineCount:5,  ownerName:'Laura Sánchez',   createdDate:'2026-01-15' }
        ]
    },

    ALL: {
        pipeline: 1240000, closedWon: 487000, totalQ: 218, accepted: 73, winRate: 45.6,
        avgDays: 18, avgDeal: 5400, avgDisc: 8.8, trend: '+38.2%', trendQ: '+32.8%',
        statuses: [
            { status:'Cerrado Ganado',         count:73, totalValue: 487000 },
            { status:'En Negociación',         count:22, totalValue: 195000 },
            { status:'Aceptado',               count:28, totalValue: 168000 },
            { status:'Presentado al Cliente',  count:19, totalValue: 142000 },
            { status:'Pendiente de Firma',     count:14, totalValue: 98000 },
            { status:'Aprobado',               count:12, totalValue: 84000 },
            { status:'En Revisión',            count:11, totalValue: 67000 },
            { status:'Contraoferta',           count:8,  totalValue: 52000 },
            { status:'Pendiente Aprobación',   count:7,  totalValue: 38000 },
            { status:'Revisión Legal',         count:5,  totalValue: 31000 },
            { status:'Borrador',               count:9,  totalValue: 22000 },
            { status:'Rechazado',              count:6,  totalValue: 18000 },
            { status:'Cerrado Perdido',        count:3,  totalValue: 12000 },
            { status:'Expirado',               count:1,  totalValue: 4500 }
        ],
        months: [
            { monthLabel:'Abr 25', monthKey:'ab25', quoteCount:14, totalValue:42000,  wonCount:5 },
            { monthLabel:'May 25', monthKey:'m25',  quoteCount:18, totalValue:55000,  wonCount:7 },
            { monthLabel:'Jun 25', monthKey:'j25',  quoteCount:16, totalValue:48000,  wonCount:6 },
            { monthLabel:'Jul 25', monthKey:'jl',   quoteCount:21, totalValue:63000,  wonCount:9 },
            { monthLabel:'Ago 25', monthKey:'ag',   quoteCount:23, totalValue:71000,  wonCount:8 },
            { monthLabel:'Sep 25', monthKey:'s25',  quoteCount:19, totalValue:58000,  wonCount:7 },
            { monthLabel:'Oct 25', monthKey:'o25',  quoteCount:26, totalValue:82000,  wonCount:11 },
            { monthLabel:'Nov 25', monthKey:'n25',  quoteCount:24, totalValue:78000,  wonCount:10 },
            { monthLabel:'Dic 25', monthKey:'d25',  quoteCount:29, totalValue:95000,  wonCount:14 },
            { monthLabel:'Ene 26', monthKey:'e26',  quoteCount:27, totalValue:88000,  wonCount:12 },
            { monthLabel:'Feb 26', monthKey:'f26',  quoteCount:31, totalValue:107000, wonCount:15 },
            { monthLabel:'Mar 26', monthKey:'m26',  quoteCount:35, totalValue:124000, wonCount:18 }
        ],
        products: [
            { productName:'Camiseta Adulto Premium',     quoteAppearances:89, totalQuantity:14200, totalRevenue:198800, avgDiscount: 7.2 },
            { productName:'Bolígrafo Táctil Aluminio',   quoteAppearances:76, totalQuantity:38000, totalRevenue:95000,  avgDiscount: 5.1 },
            { productName:'Mochila Portátil 15"',        quoteAppearances:54, totalQuantity:4300,  totalRevenue:86000,  avgDiscount: 8.5 },
            { productName:'Botella Térmica 500ml',       quoteAppearances:51, totalQuantity:12750, totalRevenue:76500,  avgDiscount: 6.3 },
            { productName:'Gorra Algodón Orgánico',      quoteAppearances:48, totalQuantity:9600,  totalRevenue:67200,  avgDiscount: 4.8 },
            { productName:'Sudadera Unisex Eco',         quoteAppearances:42, totalQuantity:3360,  totalRevenue:63840,  avgDiscount: 9.1 },
            { productName:'Bolsa Tote Reciclada',        quoteAppearances:39, totalQuantity:19500, totalRevenue:48750,  avgDiscount: 3.2 },
            { productName:'Paraguas Automático XL',      quoteAppearances:35, totalQuantity:3500,  totalRevenue:45500,  avgDiscount: 5.7 },
            { productName:'Set Escritorio Bambú',        quoteAppearances:31, totalQuantity:2480,  totalRevenue:42160,  avgDiscount: 6.9 },
            { productName:'Polo Técnico Dry-Fit',        quoteAppearances:28, totalQuantity:5040,  totalRevenue:40320,  avgDiscount: 7.8 }
        ],
        packs: [
            { id:'p1', name:'Pack Bienvenida Empleado',  items:'Camiseta + Mochila + Botella + Bolígrafo', sold:142, revenue:28400, trend:'+32%', trendClass:'trend--positive' },
            { id:'p2', name:'Pack Evento Corporativo',    items:'Gorra + Camiseta + Bolsa Tote + Lanyard', sold:98,  revenue:14700, trend:'+18%', trendClass:'trend--positive' },
            { id:'p3', name:'Pack Executive Gift',        items:'Set Bambú + Paraguas XL + Polo Técnico',  sold:67,  revenue:20100, trend:'+45%', trendClass:'trend--positive' },
            { id:'p4', name:'Pack Escolar Solidario',     items:'Mochila + Set Escritura + Botella',        sold:54,  revenue:8100,  trend:'+12%', trendClass:'trend--positive' },
            { id:'p5', name:'Pack Verano',                items:'Gorra + Botella + Abanico + Bolsa Playa', sold:41,  revenue:5330,  trend:'Nuevo', trendClass:'trend--neutral' }
        ],
        upsell: { upsellRev: 156000, crossRev: 98000, upsellRate:'38.2%', crossRate:'27.4%', avgItems:'4.7', repeat:'62%' },
        crossPairs: [
            { id:'cs1', from:'Camiseta Adulto', to:'Bolígrafo Táctil',  frequency:67, convRate:'78%', barWidth:'width:95%' },
            { id:'cs2', from:'Mochila Portátil', to:'Botella Térmica',  frequency:52, convRate:'72%', barWidth:'width:78%' },
            { id:'cs3', from:'Gorra Algodón',    to:'Camiseta Adulto',  frequency:44, convRate:'65%', barWidth:'width:66%' },
            { id:'cs4', from:'Sudadera Unisex',  to:'Polo Técnico',     frequency:31, convRate:'58%', barWidth:'width:46%' },
            { id:'cs5', from:'Set Bambú',         to:'Paraguas XL',     frequency:23, convRate:'52%', barWidth:'width:34%' },
            { id:'cs6', from:'Bolsa Tote',        to:'Gorra Algodón',   frequency:19, convRate:'46%', barWidth:'width:28%' }
        ],
        ai: { total:312, rate:'59.9%', revenue: 234000 },
        aiRows: [
            { id:'ai1', type:'Next Best Product',  icon:'utility:sparkle',  rate:'66%', revenue: 98000,  barWidth:'width:90%' },
            { id:'ai2', type:'Upsell Sugerido',     icon:'utility:trending', rate:'59%', revenue: 72000,  barWidth:'width:66%' },
            { id:'ai3', type:'Bundle Recomendado',   icon:'utility:package',  rate:'61%', revenue: 41000,  barWidth:'width:38%' },
            { id:'ai4', type:'Descuento Óptimo',     icon:'utility:percent',  rate:'47%', revenue: 18000,  barWidth:'width:16%' },
            { id:'ai5', type:'Reactivación Cliente', icon:'utility:rotate',   rate:'38%', revenue: 5000,   barWidth:'width:5%' }
        ],
        aging: [
            { label:'< 3 días',   count:18, severity:'fresh' },
            { label:'3-7 días',   count:14, severity:'fresh' },
            { label:'7-14 días',  count:11, severity:'normal' },
            { label:'15-21 días', count:8,  severity:'normal' },
            { label:'22-30 días', count:5,  severity:'aging' },
            { label:'31-45 días', count:3,  severity:'aging' },
            { label:'46-60 días', count:2,  severity:'stale' },
            { label:'> 60 días',  count:1,  severity:'stale' }
        ],
        agingTotal: 62,
        discBuckets: [
            { label:'Sin dto.',  count:312, percentage: 28.5 },
            { label:'1-5%',      count:287, percentage: 26.2 },
            { label:'6-10%',     count:224, percentage: 20.5 },
            { label:'11-15%',    count:148, percentage: 13.5 },
            { label:'16-25%',    count:89,  percentage: 8.1 },
            { label:'>25%',      count:35,  percentage: 3.2 }
        ],
        discTypes: [
            { id:'dt1', type:'Volumen (>500 uds)',       avgDiscount:'12.4%', quotes:67, impact: -83000 },
            { id:'dt2', type:'Cliente Recurrente',        avgDiscount:'8.7%',  quotes:54, impact: -47000 },
            { id:'dt3', type:'Promoción Temporal',        avgDiscount:'15.2%', quotes:38, impact: -58000 },
            { id:'dt4', type:'Pack Promocional',          avgDiscount:'18.5%', quotes:29, impact: -54000 },
            { id:'dt5', type:'Cierre Rápido (<7 días)',   avgDiscount:'6.3%',  quotes:22, impact: -14000 },
            { id:'dt6', type:'Negociación Especial',      avgDiscount:'22.1%', quotes:8,  impact: -18000 }
        ],
        reps: [
            { repId:'r1', repName:'María García López',    totalValue:187000, winRate:50.0 },
            { repId:'r2', repName:'Carlos Rodríguez Sanz', totalValue:156000, winRate:45.7 },
            { repId:'r3', repName:'Ana Martínez Ruiz',     totalValue:134000, winRate:46.7 },
            { repId:'r4', repName:'Javier Fernández Gil',  totalValue:112000, winRate:39.3 },
            { repId:'r5', repName:'Laura Sánchez Díaz',    totalValue:98000,  winRate:40.0 },
            { repId:'r6', repName:'Pedro Navarro Ruiz',    totalValue:87000,  winRate:36.4 },
            { repId:'r7', repName:'Elena Torres Vega',     totalValue:76000,  winRate:35.0 },
            { repId:'r8', repName:'Miguel López Castro',   totalValue:64000,  winRate:33.3 }
        ],
        quotes: [
            { id:'q1',  quoteNumber:'QT-2026-0218', oppName:'Telefónica – Evento Anual',           status:'En Negociación',        totalValue:28500, lineCount:6,  ownerName:'María García',    createdDate:'2026-04-12' },
            { id:'q2',  quoteNumber:'QT-2026-0217', oppName:'BBVA – Welcome Pack Nuevos',          status:'Pendiente de Firma',    totalValue:18200, lineCount:4,  ownerName:'Carlos Rodríguez',createdDate:'2026-04-11' },
            { id:'q3',  quoteNumber:'QT-2026-0216', oppName:'Iberdrola – Sostenibilidad Q2',       status:'Aceptado',              totalValue:34800, lineCount:8,  ownerName:'Ana Martínez',    createdDate:'2026-04-10' },
            { id:'q4',  quoteNumber:'QT-2026-0215', oppName:'Repsol – Campaña Verano',             status:'Presentado al Cliente', totalValue:22100, lineCount:5,  ownerName:'Javier Fernández',createdDate:'2026-04-09' },
            { id:'q5',  quoteNumber:'QT-2026-0214', oppName:'Mapfre – Merchandising Oficinas',     status:'Aprobado',              totalValue:15600, lineCount:7,  ownerName:'Laura Sánchez',   createdDate:'2026-04-08' },
            { id:'q6',  quoteNumber:'QT-2026-0213', oppName:'Caixabank – Feria Empleo',            status:'Cerrado Ganado',        totalValue:41200, lineCount:9,  ownerName:'María García',    createdDate:'2026-04-07' },
            { id:'q7',  quoteNumber:'QT-2026-0212', oppName:'Inditex – Onboarding Pack',           status:'En Revisión',           totalValue:52000, lineCount:12, ownerName:'Pedro Navarro',   createdDate:'2026-03-15' },
            { id:'q8',  quoteNumber:'QT-2026-0211', oppName:'Acciona – RSC Campaña',               status:'Contraoferta',          totalValue:19800, lineCount:5,  ownerName:'Elena Torres',    createdDate:'2026-03-08' },
            { id:'q9',  quoteNumber:'QT-2026-0210', oppName:'Santander – Día del Cliente',         status:'Cerrado Ganado',        totalValue:27300, lineCount:6,  ownerName:'Carlos Rodríguez',createdDate:'2026-02-20' },
            { id:'q10', quoteNumber:'QT-2026-0209', oppName:'Endesa – Pack Executive',             status:'Aceptado',              totalValue:31500, lineCount:4,  ownerName:'Ana Martínez',    createdDate:'2026-02-14' },
            { id:'q11', quoteNumber:'QT-2026-0208', oppName:'Ferrovial – Safety Week',             status:'Rechazado',             totalValue:8900,  lineCount:3,  ownerName:'Javier Fernández',createdDate:'2026-01-28' },
            { id:'q12', quoteNumber:'QT-2026-0207', oppName:'Naturgy – Puertas Abiertas',          status:'Pendiente Aprobación',  totalValue:14200, lineCount:5,  ownerName:'Laura Sánchez',   createdDate:'2026-01-15' },
            { id:'q13', quoteNumber:'QT-2026-0206', oppName:'Vueling – Uniformes Crew',            status:'Revisión Legal',        totalValue:67000, lineCount:15, ownerName:'María García',    createdDate:'2025-12-10' },
            { id:'q14', quoteNumber:'QT-2026-0205', oppName:'El Corte Inglés – Black Friday',      status:'Cerrado Ganado',        totalValue:43500, lineCount:10, ownerName:'Pedro Navarro',   createdDate:'2025-11-22' },
            { id:'q15', quoteNumber:'QT-2026-0204', oppName:'Mercadona – Navidad Empleados',       status:'Expirado',              totalValue:11800, lineCount:4,  ownerName:'Elena Torres',    createdDate:'2025-10-18' }
        ]
    }
};

function _n(v) { return Number(v || 0); }

export default class CeoQuoteDashboard extends NavigationMixin(LightningElement) {
    @track selectedPeriod = 'THIS_QUARTER';
    @track activeStatusFilter = '';
    @track sortField = 'createdDate';
    @track sortDirection = 'desc';
    _loaded = false;

    connectedCallback() {
        // eslint-disable-next-line @lwc/lwc/no-async-operation
        setTimeout(() => { this._loaded = true; }, 600);
    }
    get isLoading() { return !this._loaded; }
    get hasError() { return false; }
    get hasData() { return this._loaded; }
    get _d() { return DATA[this.selectedPeriod] || DATA.ALL; }

    get currentDateFormatted() {
        return new Date().toLocaleDateString('es-ES', { weekday:'long', year:'numeric', month:'long', day:'numeric' });
    }

    get periodOptions() {
        return [
            { label:'Este Mes', value:'THIS_MONTH' },
            { label:'Este Trimestre', value:'THIS_QUARTER' },
            { label:'Este Año', value:'THIS_YEAR' },
            { label:'Todo', value:'ALL' }
        ].map(o => ({ ...o, isActive: o.value === this.selectedPeriod,
            cssClass: 'period-tab' + (o.value === this.selectedPeriod ? ' period-tab--active' : '') }));
    }
    handlePeriodChange(event) { this.selectedPeriod = event.currentTarget.dataset.period; this.activeStatusFilter = ''; }
    handleRetry() { this._loaded = false; this.connectedCallback(); }

    // ═══ KPIs ═══
    get formattedPipeline()   { return this._fc(this._d.pipeline); }
    get formattedClosedWon()  { return this._fc(this._d.closedWon); }
    get acceptedCount()       { return this._d.accepted; }
    get totalQuotesFormatted(){ return this._d.totalQ; }
    get formattedWinRate()    { return this._d.winRate.toFixed(1)+'%'; }
    get formattedAvgDeal()    { return this._fc(this._d.avgDeal); }
    get formattedAvgDiscount(){ return this._d.avgDisc.toFixed(1)+'%'; }
    get formattedAvgDays()    { return this._d.avgDays.toString(); }
    get pipelineTrendIcon()   { return 'utility:arrowup'; }
    get pipelineTrendClass()  { return 'trend--positive'; }
    get pipelineTrendText()   { return this._d.trend+' vs anterior'; }
    get quotesTrendIcon()     { return 'utility:arrowup'; }
    get quotesTrendClass()    { return 'trend--positive'; }
    get quotesTrendText()     { return this._d.trendQ+' vs anterior'; }
    get winRateGaugeStyle()   { const w=this._d.winRate; return `width:${w}%;background:${w>=45?'#10b981':w>=35?'#f59e0b':'#ef4444'}`; }
    get hasMonthlyTrend()     { return true; }
    get pipelineSparkline() {
        const vals = this._d.months.map(m => m.totalValue);
        if (vals.length < 2) return '';
        const mx=Math.max(...vals), mn=Math.min(...vals), rg=mx-mn||1, s=120/(vals.length-1);
        return vals.map((v,i)=>`${(i*s).toFixed(1)},${(32-((v-mn)/rg)*28-2).toFixed(1)}`).join(' ');
    }

    // ═══ STATUS PIPELINE ═══
    get hasStatusData() { return true; }
    get computedStatusSegments() {
        const raw = this._d.statuses;
        const mx = Math.max(...raw.map(s=>s.totalValue),1);
        return raw.map(s => { const c=STATUS_COLORS[s.status]||DEFAULT_SC; const pct=Math.max(4,(s.totalValue/mx)*100);
            return {...s, formattedValue:this._fc(s.totalValue), badgeStyle:`background:${c.bg};color:${c.text}`, barStyle:`width:${pct}%`}; });
    }
    handleStatusFilter(event) { const st=event.currentTarget.dataset.status; this.activeStatusFilter=this.activeStatusFilter===st?'':st; }
    clearStatusFilter() { this.activeStatusFilter=''; }

    // ═══ MONTHLY ═══
    get computedMonthlyBars() {
        const data=this._d.months; const mx=Math.max(...data.map(d=>d.totalValue),1);
        return data.map(d => { const tPct=Math.max(3,(d.totalValue/mx)*100); const wPct=Math.max(0,(d.wonCount/(d.quoteCount||1))*d.totalValue/mx*100);
            return {...d, formattedValue:this._fcs(d.totalValue), totalBarStyle:`height:${tPct}%`, wonBarStyle:`height:${wPct}%`,
                tooltip:`${d.monthLabel}: ${d.quoteCount} quotes (${d.wonCount} ganados) — ${this._fc(d.totalValue)}`}; });
    }

    // ═══ AGING ═══
    get computedAgingBuckets() {
        const raw=this._d.aging; const mx=Math.max(...raw.map(b=>b.count),1);
        return raw.map(b=>({...b, barStyle:`width:${Math.max(5,(b.count/mx)*100)}%`, barClass:'aging-bar-fill'}));
    }
    get agingTotalOpen() { return this._d.agingTotal; }

    // ═══ TOP PRODUCTS ═══
    get hasProducts() { return true; }
    get computedTopProducts() {
        return this._d.products.map((p,i)=>({...p, rank:i+1, formattedRevenue:this._fc(p.totalRevenue),
            formattedQty:Math.round(p.totalQuantity).toLocaleString('es-ES'), hasDiscount:p.avgDiscount>0, formattedDiscount:Number(p.avgDiscount).toFixed(1)}));
    }

    // ═══ PACKS ═══
    get computedPacks() { return this._d.packs.map(p=>({...p, formattedRevenue:this._fc(p.revenue)})); }

    // ═══ UPSELL ═══
    get computedUpsellMetrics() { const u=this._d.upsell; return { upsellRevenue:this._fc(u.upsellRev), upsellRate:u.upsellRate, crossSellRevenue:this._fc(u.crossRev),
        crossSellRate:u.crossRate, avgItemsPerQuote:u.avgItems, repeatCustomerRate:u.repeat }; }
    get computedCrossSellPairs() { return this._d.crossPairs; }

    // ═══ AI ═══
    get computedAiMetrics() { const a=this._d.ai; return { totalRecommendations:a.total, acceptanceRate:a.rate, revenueFromAi:this._fc(a.revenue) }; }
    get computedAiRecommendations() { return this._d.aiRows.map(r=>({...r, revenue:this._fc(r.revenue)})); }

    // ═══ DISCOUNTS ═══
    get computedDiscountBuckets() {
        return this._d.discBuckets.map((d,i)=>{ const color=DISC_COLORS[i]||'#94a3b8';
            return {...d, formattedPct:Math.round(d.percentage)+'%', gaugeStyle:`background:conic-gradient(${color} ${d.percentage*3.6}deg, #e2e8f0 0)`, ariaLabel:`${d.label}: ${Math.round(d.percentage)}%`}; });
    }
    get computedDiscountByType() {
        return this._d.discTypes.map(dt=>({...dt, impact:this._fc(dt.impact), barWidth:`width:${Math.min(90,Math.max(10,dt.quotes*1.3))}%`}));
    }

    // ═══ REPS ═══
    get hasReps() { return true; }
    get computedRepLeaderboard() {
        const reps=this._d.reps; const mx=Math.max(...reps.map(r=>r.totalValue),1);
        return reps.map((r,i)=>{ const color=POS_COLORS[i]||'#94a3b8'; const w=r.repName.split(' '); const ini=(w[0][0]+w[1][0]).toUpperCase();
            return {...r, position:i+1, initials:ini, formattedValue:this._fc(r.totalValue), formattedWinRate:Number(r.winRate).toFixed(0)+'%',
                barStyle:`width:${Math.max(5,(r.totalValue/mx)*100)}%;background:${color}`, avatarStyle:`background:${color}`}; });
    }

    // ═══ TABLE ═══
    get filteredQuotes() { let q=this._d.quotes; if(this.activeStatusFilter){q=q.filter(x=>x.status===this.activeStatusFilter);} return this._sortQ(q); }
    get hasFilteredQuotes() { return this.filteredQuotes.length>0; }
    get displayedQuotes() {
        return this.filteredQuotes.map(q=>{ const c=STATUS_COLORS[q.status]||DEFAULT_SC;
            return {...q, formattedValue:this._fc(q.totalValue), formattedDate:new Date(q.createdDate).toLocaleDateString('es-ES',{day:'2-digit',month:'short'}), statusBadgeStyle:`background:${c.bg};color:${c.text}`}; });
    }
    handleSort(event) { const f=event.currentTarget.dataset.field; if(this.sortField===f){this.sortDirection=this.sortDirection==='asc'?'desc':'asc';}else{this.sortField=f;this.sortDirection='desc';} }
    get sortIcon() { return this.sortDirection==='asc'?'utility:arrowup':'utility:arrowdown'; }
    get isSortQuoteNumber(){return this.sortField==='quoteNumber';}get isSortStatus(){return this.sortField==='status';}get isSortTotalValue(){return this.sortField==='totalValue';}get isSortCreatedDate(){return this.sortField==='createdDate';}
    _sortQ(quotes) { const f=this.sortField,dir=this.sortDirection==='asc'?1:-1; return[...quotes].sort((a,b)=>{let vA=a[f],vB=b[f];if(vA==null)vA='';if(vB==null)vB='';if(typeof vA==='number')return(vA-vB)*dir;if(f==='createdDate')return(new Date(vA)-new Date(vB))*dir;return String(vA).localeCompare(String(vB))*dir;}); }
    handleQuoteClick(event) { const qid=event.currentTarget.dataset.id; if(qid){this[NavigationMixin.Navigate]({type:'standard__recordPage',attributes:{recordId:qid,objectApiName:'Quote',actionName:'view'}});} }
    handleKpiClick() {}

    // ═══ FORMAT ═══
    _fc(v) { v=_n(v); if(v===0)return '0 €'; const neg=v<0?'-':''; const a=Math.abs(v); if(a>=1e6)return neg+Number(a/1e6).toFixed(1)+'M €'; if(a>=1e3)return neg+Math.round(a/1e3).toLocaleString('es-ES')+'K €'; return neg+Math.round(a).toLocaleString('es-ES')+' €'; }
    _fcs(v) { v=_n(v); if(v===0)return''; if(Math.abs(v)>=1e6)return Number(v/1e6).toFixed(1)+'M'; if(Math.abs(v)>=1e3)return Math.round(v/1e3)+'K'; return Math.round(v).toString(); }
}

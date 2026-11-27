#!/usr/bin/env python3
"""
Generates rich, authentic Vadodara city bus network data for Vadodara Bus Buddy.
Generates:
- lib/data/destinations_data.dart (50+ destinations)
- lib/data/routes_data.dart (40 lines with bidirectional stops & polylines)
- lib/data/fleet_data.dart (120+ buses with layouts & driver names)
- lib/data/popular_pairs_data.dart (50+ popular pairs)
- lib/core/constants/fare_config.dart
"""

import math
import random

# Fixed random seed for reproducible initial fleet generation
random.seed(42)

destinations = [
    {
        "id": "railway_station",
        "name": "Vadodara Railway Station",
        "gujaratiName": "વડોદરા રેલ્વે સ્ટેશન",
        "lat": 22.3106,
        "lng": 73.1812,
        "alternates": ["Baroda Railway Station", "Vadodara Junction", "Station", "BRC", "Baroda Station"],
        "stops": ["Platform 1 City Bus Stop", "Station Circle West"]
    },
    {
        "id": "sayajigunj",
        "name": "Sayajigunj (ST Depot)",
        "gujaratiName": "સયાજીગંજ (એસ.ટી. ડેપો)",
        "lat": 22.3082,
        "lng": 73.1840,
        "alternates": ["Central Bus Station", "ST Depot", "Sayaji Gunj", "CBS Vadodara"],
        "stops": ["Central Bus Station", "Sayajigunj Tower"]
    },
    {
        "id": "alkapuri",
        "name": "Alkapuri",
        "gujaratiName": "અલકાપુરી",
        "lat": 22.3115,
        "lng": 73.1708,
        "alternates": ["Alkapuri Circle", "RC Dutt Road", "Aradhana Cinema"],
        "stops": ["Alkapuri Circle", "Productivity House"]
    },
    {
        "id": "akota",
        "name": "Akota",
        "gujaratiName": "અકોટા",
        "lat": 22.2965,
        "lng": 73.1740,
        "alternates": ["Akota Stadium", "Akota Garden", "Dandia Bazar Bridge"],
        "stops": ["Akota Garden", "Akota Bridge Cross"]
    },
    {
        "id": "manjalpur",
        "name": "Manjalpur",
        "gujaratiName": "માંજલપુર",
        "lat": 22.2638,
        "lng": 73.1935,
        "alternates": ["Manjalpur Naka", "Darbar Chowkdi", "Manjalpur Bus Stand"],
        "stops": ["Manjalpur Bus Stand", "Darbar Chowkdi"]
    },
    {
        "id": "makarpura",
        "name": "Makarpura",
        "gujaratiName": "મકરપુરા",
        "lat": 22.2450,
        "lng": 73.1925,
        "alternates": ["Makarpura Depot", "Makarpura Bus Terminal", "Novino Battery"],
        "stops": ["Makarpura Bus Terminal", "Novino Circle"]
    },
    {
        "id": "fatehgunj",
        "name": "Fatehgunj",
        "gujaratiName": "ફતેહગંજ",
        "lat": 22.3245,
        "lng": 73.1878,
        "alternates": ["Fatehgunj Circle", "University Pavilion", "Narhari Hospital"],
        "stops": ["Fatehgunj Circle", "Seven Seas Mall"]
    },
    {
        "id": "karelibaug",
        "name": "Karelibaug",
        "gujaratiName": "કારેલીબાગ",
        "lat": 22.3200,
        "lng": 73.2085,
        "alternates": ["Kareli Baug", "Water Tank", "Karelibaug Char Rasta"],
        "stops": ["Karelibaug Water Tank", "Amrapali Cinema"]
    },
    {
        "id": "nizampura",
        "name": "Nizampura",
        "gujaratiName": "નિઝામપુરા",
        "lat": 22.3360,
        "lng": 73.1780,
        "alternates": ["Nizampura Bus Stop", "Sardar Patel Statue Nizampura"],
        "stops": ["Nizampura Main Stop", "Swaminarayan Temple"]
    },
    {
        "id": "sama",
        "name": "Sama",
        "gujaratiName": "સમા",
        "lat": 22.3420,
        "lng": 73.2050,
        "alternates": ["Sama Talav", "New Sama Road", "Sama Indoor Sports"],
        "stops": ["Sama Lake Stop", "Sama Cross Road"]
    },
    {
        "id": "gotri",
        "name": "Gotri",
        "gujaratiName": "ગોત્રી",
        "lat": 22.3130,
        "lng": 73.1380,
        "alternates": ["Gotri Hospital", "GMERS Gotri", "Gotri Talav"],
        "stops": ["GMERS Gotri Hospital", "Gotri Water Tank"]
    },
    {
        "id": "gorwa",
        "name": "Gorwa",
        "gujaratiName": "ગોરવા",
        "lat": 22.3270,
        "lng": 73.1530,
        "alternates": ["Gorwa Workshop", "Gorwa BIDC", "Alembic Gorwa"],
        "stops": ["Gorwa Workshop", "Panchvati Gorwa"]
    },
    {
        "id": "subhanpura",
        "name": "Subhanpura",
        "gujaratiName": "સુભાનપુરા",
        "lat": 22.3210,
        "lng": 73.1630,
        "alternates": ["Subhanpura High Tension", "IPCL Circle"],
        "stops": ["Subhanpura Main Stop", "High Tension Naka"]
    },
    {
        "id": "tandalja",
        "name": "Tandalja",
        "gujaratiName": "તાંદલજા",
        "lat": 22.2850,
        "lng": 73.1520,
        "alternates": ["Tandalja Road", "Ashwamegh", "Sun Pharma Road"],
        "stops": ["Tandalja Char Rasta", "Sun Pharma Cross"]
    },
    {
        "id": "vasna",
        "name": "Vasna",
        "gujaratiName": "વાસણા",
        "lat": 22.2780,
        "lng": 73.1430,
        "alternates": ["Vasna Road", "Vasna Bhayli Road", "Saiyed Vasna"],
        "stops": ["Vasna Main Stop", "D-Mart Vasna Road"]
    },
    {
        "id": "bhayli",
        "name": "Bhayli",
        "gujaratiName": "ભાયલી",
        "lat": 22.2720,
        "lng": 73.1090,
        "alternates": ["Bhayli Station", "Bhayli Gam", "Navrachana University"],
        "stops": ["Bhayli Canal Crossing", "Navrachana University Gate"]
    },
    {
        "id": "harni",
        "name": "Harni",
        "gujaratiName": "હરણી",
        "lat": 22.3370,
        "lng": 73.2250,
        "alternates": ["Harni Motnath", "Harni Lake", "Harni Road"],
        "stops": ["Motnath Mahadev", "Harni Lake Stop"]
    },
    {
        "id": "waghodia_road",
        "name": "Waghodia Road",
        "gujaratiName": "વાઘોડિયા રોડ",
        "lat": 22.2980,
        "lng": 73.2380,
        "alternates": ["Waghodia Chowkdi", "Prabhat Nagar", "D-Mart Waghodia"],
        "stops": ["Waghodia Chowkdi", "Parivar Char Rasta"]
    },
    {
        "id": "ajwa_road",
        "name": "Ajwa Road",
        "gujaratiName": "આજવા રોડ",
        "lat": 22.3150,
        "lng": 73.2350,
        "alternates": ["Ajwa Chowkdi", "Kamlanagar Lake", "Sayaji Park"],
        "stops": ["Ajwa Chowkdi Stop", "Kamlanagar Lake Gate"]
    },
    {
        "id": "pratapnagar",
        "name": "Pratapnagar",
        "gujaratiName": "પ્રતાપનગર",
        "lat": 22.2830,
        "lng": 73.2050,
        "alternates": ["Pratapnagar Railway Station", "Pratapnagar HQ", "Railway Colony"],
        "stops": ["Pratapnagar Bridge", "National Academy of Indian Railways"]
    },
    {
        "id": "raopura",
        "name": "Raopura",
        "gujaratiName": "રાવપુરા",
        "lat": 22.3030,
        "lng": 73.2010,
        "alternates": ["Raopura Tower", "Kothi Compound", "Collector Office"],
        "stops": ["Raopura Tower Stop", "Kothi Kacheri"]
    },
    {
        "id": "mandvi",
        "name": "Mandvi",
        "gujaratiName": "માંડવી",
        "lat": 22.2985,
        "lng": 73.2080,
        "alternates": ["Mandvi Gate", "Old City Mandvi", "Gharial Gate"],
        "stops": ["Mandvi Gate Stop", "Lehripura Gate"]
    },
    {
        "id": "dandia_bazaar",
        "name": "Dandia Bazaar",
        "gujaratiName": "દાંડિયા બજાર",
        "lat": 22.2980,
        "lng": 73.1960,
        "alternates": ["Dandia Bazar", "Fire Brigade", "Maharani Chimnabai"],
        "stops": ["Dandia Bazaar Fire Station", "Kashiba Children Hospital"]
    },
    {
        "id": "navayard",
        "name": "Navayard",
        "gujaratiName": "નવા યાર્ડ",
        "lat": 22.3310,
        "lng": 73.1710,
        "alternates": ["Nava Yard", "Chhani Jakat Naka Yard", "Loco Shed"],
        "stops": ["Navayard Main Gate", "Loco Colony"]
    },
    {
        "id": "race_course",
        "name": "Race Course",
        "gujaratiName": "રેસ કોર્સ",
        "lat": 22.3165,
        "lng": 73.1670,
        "alternates": ["Racecourse Circle", "Inox Race Course", "Chakli Circle"],
        "stops": ["Race Course Circle", "Inox Cinema Stop"]
    },
    {
        "id": "productivity_road",
        "name": "Productivity Road",
        "gujaratiName": "પ્રોડક્ટિવિટી રોડ",
        "lat": 22.3040,
        "lng": 73.1680,
        "alternates": ["Productivity Rd", "Alkapuri Club", "Shital Baug"],
        "stops": ["Productivity Road Stop", "Akota Alkapuri Link"]
    },
    {
        "id": "kala_ghoda",
        "name": "Expressway / Kala Ghoda",
        "gujaratiName": "કાળા ઘોડા / સયાજી બાગ",
        "lat": 22.3125,
        "lng": 73.1895,
        "alternates": ["Kala Ghoda Circle", "Sayaji Baug Gate 1", "Kamati Baug"],
        "stops": ["Kala Ghoda Circle Stop", "Sayaji Baug Main Gate"]
    },
    {
        "id": "laxmipura",
        "name": "Laxmipura",
        "gujaratiName": "લક્ષ્મીપુરા",
        "lat": 22.3300,
        "lng": 73.1400,
        "alternates": ["Laxmipura Lake", "Subhanpura Laxmipura Road"],
        "stops": ["Laxmipura Gam Stop", "Laxmipura Lake Garden"]
    },
    {
        "id": "atladara",
        "name": "Atladara",
        "gujaratiName": "અટલાદરા",
        "lat": 22.2710,
        "lng": 73.1600,
        "alternates": ["Atladara BAPS Swaminarayan Temple", "Atladara Railway Station"],
        "stops": ["BAPS Swaminarayan Mandir Gate", "Atladara Fatak"]
    },
    {
        "id": "kalali",
        "name": "Kalali",
        "gujaratiName": "કલાલી",
        "lat": 22.2610,
        "lng": 73.1700,
        "alternates": ["Kalali Bridge", "Delhi Public School Kalali", "Kalali Gam"],
        "stops": ["Kalali Phatak", "DPS Kalali Turn"]
    },
    {
        "id": "vadsar",
        "name": "Vadsar",
        "gujaratiName": "વડસર",
        "lat": 22.2510,
        "lng": 73.1800,
        "alternates": ["Vadsar Bridge", "Vadsar GIDC", "Bill Vadsar Road"],
        "stops": ["Vadsar Bridge Stop", "Vadsar Gam Cross"]
    },
    {
        "id": "jetalpur",
        "name": "Jetalpur",
        "gujaratiName": "જેતલપુર",
        "lat": 22.3060,
        "lng": 73.1730,
        "alternates": ["Jetalpur Road", "Alkapuri Jetalpur Bridge", "Railway Officers Colony"],
        "stops": ["Jetalpur Bridge Stop", "Railway Officers Enclave"]
    },
    {
        "id": "chhani",
        "name": "Chhani",
        "gujaratiName": "છાણી",
        "lat": 22.3680,
        "lng": 73.1810,
        "alternates": ["Chhani Jakat Naka", "Chhani Gam", "GSFC Gate Chhani"],
        "stops": ["Chhani Jakat Naka", "Chhani Gam Stand"]
    },
    {
        "id": "tarsali",
        "name": "Tarsali",
        "gujaratiName": "તરસાલી",
        "lat": 22.2490,
        "lng": 73.2200,
        "alternates": ["Tarsali Bypass", "Tarsali Chowkdi", "Dhanlaxmi Complex"],
        "stops": ["Tarsali Chowkdi Stop", "Soma Talav Tarsali Road"]
    },
    {
        "id": "manjusar",
        "name": "Manjusar GIDC",
        "gujaratiName": "મંજુસર જી.આઈ.ડી.સી.",
        "lat": 22.4600,
        "lng": 73.1800,
        "alternates": ["Manjusar Industrial", "Savli GIDC", "Bombardier Manjusar"],
        "stops": ["Manjusar GIDC Gate 1", "Alstom Savli Plant"]
    },
    {
        "id": "waghodia",
        "name": "Waghodia Town",
        "gujaratiName": "વાઘોડિયા નગર",
        "lat": 22.3000,
        "lng": 73.3800,
        "alternates": ["Waghodia Bus Stand", "Waghodia Taluka Panchayat"],
        "stops": ["Waghodia Main ST Stand", "Waghodia Cross Roads"]
    },
    {
        "id": "airport",
        "name": "Vadodara Airport (BDQ)",
        "gujaratiName": "વડોદરા એરપોર્ટ",
        "lat": 22.3325,
        "lng": 73.2260,
        "alternates": ["Harni Airport", "Civil Aerodrome", "BDQ Airport"],
        "stops": ["Airport Terminal Departures", "Air Force Station Gate"]
    },
    {
        "id": "ms_university",
        "name": "MS University",
        "gujaratiName": "એમ.એસ. યુનિવર્સિટી",
        "lat": 22.3160,
        "lng": 73.1845,
        "alternates": ["Maharaja Sayajirao University", "MSU Science Faculty", "MSU Arts Faculty"],
        "stops": ["MSU Head Office", "Faculty of Arts Stop"]
    },
    {
        "id": "parul_university",
        "name": "Parul University Area",
        "gujaratiName": "પારૂલ યુનિવર્સિટી વિસ્તાર",
        "lat": 22.2880,
        "lng": 73.3640,
        "alternates": ["Parul Campus", "Limda Campus", "Parul Sevashram Hospital"],
        "stops": ["Parul University Main Gate", "Parul Hospital"]
    },
    {
        "id": "ssg_hospital",
        "name": "SSG Hospital",
        "gujaratiName": "એસ.એસ.જી. હોસ્પિટલ",
        "lat": 22.3100,
        "lng": 73.1920,
        "alternates": ["Sayaji Civil Hospital", "Medical College Baroda", "SSG Gate"],
        "stops": ["SSG Hospital Gate 1", "Baroda Medical College"]
    },
    {
        "id": "inorbit_mall",
        "name": "Inorbit Mall & Gorwa",
        "gujaratiName": "ઇનઓર્બિટ મોલ / ગોરવા રોડ",
        "lat": 22.3250,
        "lng": 73.1650,
        "alternates": ["Inorbit Mall", "Alembic City", "Alembic Glass"],
        "stops": ["Inorbit Mall Main Gate", "Alembic Museum"]
    },
    {
        "id": "vadodara_gidc",
        "name": "Makarpura GIDC",
        "gujaratiName": "મકરપુરા જી.આઈ.ડી.સી.",
        "lat": 22.2350,
        "lng": 73.1980,
        "alternates": ["Vadodara GIDC", "Makarpura Industrial Estate", "GIDC Post Office"],
        "stops": ["GIDC Estate Office", "Heavy Engineering Zone"]
    },
    {
        "id": "danteshwar",
        "name": "Danteshwar",
        "gujaratiName": "દાંતેશ્વર",
        "lat": 22.2700,
        "lng": 73.2180,
        "alternates": ["Danteshwar Talav", "Gadhvi Chowk", "Danteshwar Bus Stop"],
        "stops": ["Danteshwar Lake Stop", "Gadhvi Smarak"]
    },
    {
        "id": "new_vip_road",
        "name": "New VIP Road",
        "gujaratiName": "ન્યુ વી.આઈ.પી. રોડ",
        "lat": 22.3280,
        "lng": 73.2200,
        "alternates": ["VIP Road Baroda", "Khodiyar Nagar VIP Road"],
        "stops": ["Khodiyar Nagar Stop", "Sardar Estate VIP Circle"]
    },
    {
        "id": "fatehpura",
        "name": "Fatehpura",
        "gujaratiName": "ફતેહપુરા",
        "lat": 22.3130,
        "lng": 73.2120,
        "alternates": ["Fatehpura Char Rasta", "Adarsh High School Fatehpura"],
        "stops": ["Fatehpura Cross Roads", "Sant Kabir Road Corner"]
    },
    {
        "id": "panigate",
        "name": "Panigate",
        "gujaratiName": "પાણીગેટ",
        "lat": 22.3010,
        "lng": 73.2180,
        "alternates": ["Pani Gate", "Bhadra Kacheri Panigate", "Ayurvedic College"],
        "stops": ["Panigate Darwaja", "Government Ayurvedic Hospital"]
    },
    {
        "id": "nyay_mandir",
        "name": "Nyay Mandir",
        "gujaratiName": "ન્યાય મંદિર",
        "lat": 22.3000,
        "lng": 73.2045,
        "alternates": ["District Court", "Sursagar Lake Nyay Mandir", "Central Library"],
        "stops": ["Nyay Mandir Courts", "Sursagar West Bank"]
    },
    {
        "id": "lalbaug",
        "name": "Lalbaug",
        "gujaratiName": "લાલબાગ",
        "lat": 22.2760,
        "lng": 73.1950,
        "alternates": ["Lalbaug Bridge", "Kashivishwanath Mandir Lalbaug"],
        "stops": ["Lalbaug Overbridge", "Lalbaug Lake Garden"]
    },
    {
        "id": "sevasi",
        "name": "Sevasi",
        "gujaratiName": "સેવાસી",
        "lat": 22.3110,
        "lng": 73.1080,
        "alternates": ["Sevasi Vav", "Gotri Sevasi Road", "Sevasi Stepwell"],
        "stops": ["Sevasi Stepwell Heritage Stop", "Sevasi Canal Road"]
    },
    {
        "id": "padra_road",
        "name": "Padra Road (Old)",
        "gujaratiName": "ઓલ્ડ પાદરા રોડ",
        "lat": 22.2880,
        "lng": 73.1650,
        "alternates": ["OP Road", "Old Padra Road", "Bird Circle", "Malhar Point"],
        "stops": ["Malhar Point OP Road", "Bird Circle Stop"]
    }
]

print(f"Total destinations: {len(destinations)}")

# Map destination id to destination object
dest_by_id = {d["id"]: d for d in destinations}

# Design 40 lines
lines_spec = [
    # 1: Major Spine: Makarpura to Chhani via Station
    {"num": "1", "termA": "makarpura", "termB": "chhani", "via": "via Station & Nizampura",
     "color": 0xFFE8603C, "stops": ["makarpura", "manjalpur", "lalbaug", "pratapnagar", "sayajigunj", "railway_station", "fatehgunj", "nizampura", "navayard", "chhani"]},
    
    # 2: Waghodia Road to Gotri via Alkapuri
    {"num": "2", "termA": "waghodia_road", "termB": "gotri", "via": "via Mandvi & Alkapuri",
     "color": 0xFF2A9D8F, "stops": ["waghodia_road", "panigate", "mandvi", "raopura", "railway_station", "alkapuri", "race_course", "subhanpura", "gotri"]},

    # 3: Tarsali to Sama via Station
    {"num": "3", "termA": "tarsali", "termB": "sama", "via": "via Manjalpur & Station",
     "color": 0xFFE76F51, "stops": ["tarsali", "danteshwar", "manjalpur", "sayajigunj", "railway_station", "ms_university", "fatehgunj", "karelibaug", "sama"]},

    # 4: Gotri to Vadodara Airport via Station
    {"num": "4A", "termA": "gotri", "termB": "airport", "via": "via Alkapuri, Station & VIP Road",
     "color": 0xFFF4A261, "stops": ["gotri", "subhanpura", "race_course", "alkapuri", "railway_station", "kala_ghoda", "karelibaug", "new_vip_road", "harni", "airport"]},

    # 4B: Sevasi to Harni
    {"num": "4B", "termA": "sevasi", "termB": "harni", "via": "via Gotri, Inorbit & Airport",
     "color": 0xFF457B9D, "stops": ["sevasi", "gotri", "laxmipura", "gorwa", "inorbit_mall", "fatehgunj", "karelibaug", "harni"]},

    # 5: Manjalpur to Vadodara Railway Station (HIGH FREQUENCY HERO ROUTE)
    {"num": "5", "termA": "manjalpur", "termB": "railway_station", "via": "via Lalbaug & Sayajigunj",
     "color": 0xFF1D3557, "stops": ["manjalpur", "lalbaug", "pratapnagar", "dandia_bazaar", "sayajigunj", "railway_station"]},

    # 6: Akota to Sayajigunj (HIGH FREQUENCY HERO ROUTE)
    {"num": "6", "termA": "akota", "termB": "sayajigunj", "via": "via Productivity Rd & Jetalpur",
     "color": 0xFF388E3C, "stops": ["akota", "padra_road", "productivity_road", "jetalpur", "alkapuri", "railway_station", "sayajigunj"]},

    # 7: Bhayli to Railway Station
    {"num": "7", "termA": "bhayli", "termB": "railway_station", "via": "via Vasna & Akota",
     "color": 0xFF5C6BC0, "stops": ["bhayli", "vasna", "tandalja", "akota", "dandia_bazaar", "sayajigunj", "railway_station"]},

    # 8: Ajwa Road to Gorwa / Inorbit
    {"num": "8", "termA": "ajwa_road", "termB": "inorbit_mall", "via": "via Panigate, Station & Subhanpura",
     "color": 0xFF00897B, "stops": ["ajwa_road", "panigate", "mandvi", "nyay_mandir", "railway_station", "alkapuri", "subhanpura", "inorbit_mall"]},

    # 9: Makarpura GIDC to MS University
    {"num": "9", "termA": "vadodara_gidc", "termB": "ms_university", "via": "via Makarpura, Manjalpur & Station",
     "color": 0xFFD81B60, "stops": ["vadodara_gidc", "makarpura", "vadsar", "manjalpur", "lalbaug", "sayajigunj", "railway_station", "ms_university"]},

    # 10: Parul University to Vadodara Railway Station (CAMPUS SPECIAL)
    {"num": "10", "termA": "parul_university", "termB": "railway_station", "via": "via Waghodia Road & Panigate",
     "color": 0xFF8E24AA, "stops": ["parul_university", "waghodia", "waghodia_road", "panigate", "mandvi", "raopura", "kala_ghoda", "railway_station"]},

    # 11: Atladara to Sama via Alkapuri
    {"num": "11", "termA": "atladara", "termB": "sama", "via": "via Padra Rd, Race Course & Fatehgunj",
     "color": 0xFF3949AB, "stops": ["atladara", "kalali", "akota", "padra_road", "alkapuri", "race_course", "fatehgunj", "karelibaug", "sama"]},

    # 12: Gotri to Railway Station (HIGH FREQUENCY HERO ROUTE)
    {"num": "12", "termA": "gotri", "termB": "railway_station", "via": "via Subhanpura & Alkapuri",
     "color": 0xFF00ACC1, "stops": ["gotri", "subhanpura", "inorbit_mall", "race_course", "alkapuri", "railway_station"]},

    # 13: Manjalpur to Parul University
    {"num": "13", "termA": "manjalpur", "termB": "parul_university", "via": "via Danteshwar & Waghodia Rd",
     "color": 0xFF43A047, "stops": ["manjalpur", "danteshwar", "tarsali", "waghodia_road", "waghodia", "parul_university"]},

    # 14: Karelibaug to Akota
    {"num": "14", "termA": "karelibaug", "termB": "akota", "via": "via Kala Ghoda & Dandia Bazaar",
     "color": 0xFFFB8C00, "stops": ["karelibaug", "kala_ghoda", "ssg_hospital", "nyay_mandir", "dandia_bazaar", "akota"]},

    # 15: Chhani to Makarpura GIDC (EXPRESS LINE)
    {"num": "15", "termA": "chhani", "termB": "vadodara_gidc", "via": "via Nizampura, Station & Lalbaug",
     "color": 0xFFF4511E, "stops": ["chhani", "nizampura", "fatehgunj", "railway_station", "sayajigunj", "lalbaug", "manjalpur", "makarpura", "vadodara_gidc"]},

    # 16: Sevasi to Vadodara Railway Station
    {"num": "16", "termA": "sevasi", "termB": "railway_station", "via": "via Gotri, Subhanpura & Race Course",
     "color": 0xFF6D4C41, "stops": ["sevasi", "gotri", "subhanpura", "race_course", "alkapuri", "jetalpur", "railway_station"]},

    # 17: Harni to Manjalpur
    {"num": "17", "termA": "harni", "termB": "manjalpur", "via": "via Airport, Karelibaug & Mandvi",
     "color": 0xFF546E7A, "stops": ["harni", "airport", "new_vip_road", "fatehpura", "mandvi", "pratapnagar", "lalbaug", "manjalpur"]},

    # 18: Tandalja to MS University
    {"num": "18", "termA": "tandalja", "termB": "ms_university", "via": "via Vasna, Akota & Station",
     "color": 0xFF1E88E5, "stops": ["tandalja", "vasna", "atladara", "akota", "jetalpur", "railway_station", "ms_university"]},

    # 19: New VIP Road to Gotri
    {"num": "19", "termA": "new_vip_road", "termB": "gotri", "via": "via Karelibaug, Station & Subhanpura",
     "color": 0xFF00897B, "stops": ["new_vip_road", "karelibaug", "ssg_hospital", "railway_station", "alkapuri", "subhanpura", "gotri"]},

    # 20: Manjusar GIDC to Vadodara Railway Station (INDUSTRIAL CORRIDOR)
    {"num": "20", "termA": "manjusar", "termB": "railway_station", "via": "via Chhani & Fatehgunj",
     "color": 0xFF5E35B1, "stops": ["manjusar", "chhani", "nizampura", "fatehgunj", "ms_university", "railway_station"]},

    # 21: Vadsar to Fatehgunj
    {"num": "21", "termA": "vadsar", "termB": "fatehgunj", "via": "via Kalali, Akota & Station",
     "color": 0xFF039BE5, "stops": ["vadsar", "kalali", "atladara", "akota", "alkapuri", "railway_station", "fatehgunj"]},

    # 22: Ajwa Road to Bhayli
    {"num": "22", "termA": "ajwa_road", "termB": "bhayli", "via": "via Panigate, Mandvi, Akota & Vasna",
     "color": 0xFF7CB342, "stops": ["ajwa_road", "panigate", "mandvi", "dandia_bazaar", "akota", "tandalja", "vasna", "bhayli"]},

    # 23: Danteshwar to Inorbit Mall
    {"num": "23", "termA": "danteshwar", "termB": "inorbit_mall", "via": "via Lalbaug, Dandia Bazaar & Gorwa",
     "color": 0xFFC0CA33, "stops": ["danteshwar", "lalbaug", "dandia_bazaar", "jetalpur", "productivity_road", "gorwa", "inorbit_mall"]},

    # 24: Sama to Makarpura
    {"num": "24", "termA": "sama", "termB": "makarpura", "via": "via Fatehgunj, Station & Manjalpur",
     "color": 0xFFFB8C00, "stops": ["sama", "karelibaug", "fatehgunj", "railway_station", "sayajigunj", "pratapnagar", "manjalpur", "makarpura"]},

    # 25: Waghodia Road to Vadodara Railway Station (HIGH FREQUENCY HERO ROUTE)
    {"num": "25", "termA": "waghodia_road", "termB": "railway_station", "via": "via Panigate & Mandvi",
     "color": 0xFFE53935, "stops": ["waghodia_road", "panigate", "mandvi", "nyay_mandir", "raopura", "sayajigunj", "railway_station"]},

    # 26: Navayard to Tarsali
    {"num": "26", "termA": "navayard", "termB": "tarsali", "via": "via Station, Mandvi & Danteshwar",
     "color": 0xFF8D6E63, "stops": ["navayard", "nizampura", "fatehgunj", "railway_station", "raopura", "mandvi", "pratapnagar", "danteshwar", "tarsali"]},

    # 27: Manjalpur to Alkapuri via Akota (HIGH FREQUENCY HERO ROUTE)
    {"num": "27", "termA": "manjalpur", "termB": "alkapuri", "via": "via Lalbaug & Akota",
     "color": 0xFFE8603C, "stops": ["manjalpur", "lalbaug", "akota", "productivity_road", "alkapuri"]},

    # 27A: Manjalpur to Railway Station via Akota & Alkapuri (HERO ROUTE)
    {"num": "27A", "termA": "manjalpur", "termB": "railway_station", "via": "via Akota & Alkapuri",
     "color": 0xFFFFB300, "stops": ["manjalpur", "lalbaug", "akota", "padra_road", "alkapuri", "railway_station"]},

    # 28: SSG Hospital to Gotri
    {"num": "28", "termA": "ssg_hospital", "termB": "gotri", "via": "via Kala Ghoda, Station & Subhanpura",
     "color": 0xFF26A69A, "stops": ["ssg_hospital", "kala_ghoda", "railway_station", "alkapuri", "race_course", "subhanpura", "gotri"]},

    # 29: Fatehpura to Vasna
    {"num": "29", "termA": "fatehpura", "termB": "vasna", "via": "via Nyay Mandir & Akota",
     "color": 0xFFAB47BC, "stops": ["fatehpura", "karelibaug", "nyay_mandir", "dandia_bazaar", "akota", "tandalja", "vasna"]},

    # 30: Airport to Vadodara Railway Station (DIRECT AIRPORT SHUTTLE)
    {"num": "30", "termA": "airport", "termB": "railway_station", "via": "via Harni, VIP Road & Kala Ghoda",
     "color": 0xFF1E88E5, "stops": ["airport", "harni", "new_vip_road", "karelibaug", "kala_ghoda", "sayajigunj", "railway_station"]},

    # 31: Akota to Vadodara Railway Station (DIRECT SHUTTLE)
    {"num": "31", "termA": "akota", "termB": "railway_station", "via": "via Dandia Bazaar & Sayajigunj",
     "color": 0xFF43A047, "stops": ["akota", "dandia_bazaar", "nyay_mandir", "sayajigunj", "railway_station"]},

    # 32: Laxmipura to Makarpura
    {"num": "32", "termA": "laxmipura", "termB": "makarpura", "via": "via Gorwa, Station & Manjalpur",
     "color": 0xFFD81B60, "stops": ["laxmipura", "gorwa", "inorbit_mall", "subhanpura", "railway_station", "lalbaug", "manjalpur", "makarpura"]},

    # 33: Panigate to Chhani
    {"num": "33", "termA": "panigate", "termB": "chhani", "via": "via Fatehpura, Sama & Chhani",
     "color": 0xFF00897B, "stops": ["panigate", "mandvi", "fatehpura", "karelibaug", "sama", "chhani"]},

    # 34: Bhayli to MS University
    {"num": "34", "termA": "bhayli", "termB": "ms_university", "via": "via Vasna, Padra Rd & Station",
     "color": 0xFF5C6BC0, "stops": ["bhayli", "vasna", "padra_road", "alkapuri", "railway_station", "ms_university"]},

    # 35: Kalali to Vadodara Airport
    {"num": "35", "termA": "kalali", "termB": "airport", "via": "via Akota, Station & Harni",
     "color": 0xFFF4511E, "stops": ["kalali", "atladara", "akota", "railway_station", "kala_ghoda", "karelibaug", "airport"]},

    # 36: Gorwa to Waghodia Road
    {"num": "36", "termA": "gorwa", "termB": "waghodia_road", "via": "via Station & Panigate",
     "color": 0xFF2E7D32, "stops": ["gorwa", "inorbit_mall", "subhanpura", "alkapuri", "railway_station", "panigate", "waghodia_road"]},

    # 37: Atladara to Vadodara Railway Station
    {"num": "37", "termA": "atladara", "termB": "railway_station", "via": "via Akota & Sayajigunj",
     "color": 0xFF0288D1, "stops": ["atladara", "akota", "dandia_bazaar", "sayajigunj", "railway_station"]},

    # 38: Tarsali to Gotri
    {"num": "38", "termA": "tarsali", "termB": "gotri", "via": "via Manjalpur, Akota & Subhanpura",
     "color": 0xFFAD1457, "stops": ["tarsali", "manjalpur", "akota", "productivity_road", "race_course", "subhanpura", "gotri"]},

    # 39: Sama to Parul University
    {"num": "39", "termA": "sama", "termB": "parul_university", "via": "via Karelibaug, Ajwa Rd & Waghodia",
     "color": 0xFF6A1B9A, "stops": ["sama", "karelibaug", "ajwa_road", "waghodia_road", "waghodia", "parul_university"]},

    # 40: City Ring Circular / Vadodara GIDC to Airport
    {"num": "40", "termA": "vadodara_gidc", "termB": "airport", "via": "via Makarpura, Station & VIP Road",
     "color": 0xFFE65100, "stops": ["vadodara_gidc", "makarpura", "manjalpur", "lalbaug", "sayajigunj", "railway_station", "karelibaug", "airport"]},

    # 45B: Manjalpur to Gotri via Akota & Alkapuri (HERO CONNECTOR)
    {"num": "45B", "termA": "manjalpur", "termB": "gotri", "via": "via Akota, Alkapuri & Subhanpura",
     "color": 0xFF00796B, "stops": ["manjalpur", "akota", "padra_road", "alkapuri", "race_course", "subhanpura", "gotri"]}
]

print(f"Total lines designed: {len(lines_spec)}")

# Helper to compute distance between two coords in km
def haversine(lat1, lon1, lat2, lon2):
    R = 6371.0
    dlat = math.radians(lat2 - lat1)
    dlon = math.radians(lon2 - lon1)
    a = math.sin(dlat / 2)**2 + math.cos(math.radians(lat1)) * math.cos(math.radians(lat2)) * math.sin(dlon / 2)**2
    c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a))
    return R * c

# Generate smooth road polyline between stops
def generate_road_points(start_lat, start_lng, end_lat, end_lng, steps=6):
    points = []
    # Add subtle curve/jitter along street grid
    for i in range(steps + 1):
        t = i / steps
        # Vadodara road grid tends to follow N-S and E-W arteries
        # S-curve interpolation
        st = (1 - math.cos(t * math.pi)) / 2
        lat = start_lat + (end_lat - start_lat) * t
        lng = start_lng + (end_lng - start_lng) * st
        points.append((round(lat, 6), round(lng, 6)))
    return points

# Generate Dart Destinations file
dest_code = """// Generated authentic Vadodara destination data
import '../models/destination.dart';

final List<Destination> vadodaraDestinations = [
"""
for d in destinations:
    alts = ", ".join([f"'{a}'" for a in d["alternates"]])
    stops = ", ".join([f"'{s}'" for s in d["stops"]])
    dest_code += f"""  Destination(
    id: '{d["id"]}',
    name: '{d["name"]}',
    gujaratiName: '{d["gujaratiName"]}',
    latitude: {d["lat"]},
    longitude: {d["lng"]},
    alternateSpellings: [{alts}],
    stops: [{stops}],
  ),
"""
dest_code += """];

Destination? findDestinationById(String id) {
  for (final d in vadodaraDestinations) {
    if (d.id == id) return d;
  }
  return null;
}
"""

with open("lib/data/destinations_data.dart", "w", encoding="utf-8") as f:
    f.write(dest_code)

print("Saved lib/data/destinations_data.dart")

# Generate Routes Data
routes_code = """// Generated authentic Vadodara Bus Lines data
import 'package:latlong2/latlong.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';

final List<BusLine> vadodaraBusLines = [
"""

for line in lines_spec:
    route_num = line["num"]
    line_id = f"line_{route_num.lower()}"
    termA_name = dest_by_id[line["termA"]]["name"]
    termB_name = dest_by_id[line["termB"]]["name"]
    stops_ids = line["stops"]
    
    # Calculate stops and cumulative minutes
    stops_A = []
    cum_min = 0
    total_dist = 0.0
    for i, s_id in enumerate(stops_ids):
        d = dest_by_id[s_id]
        if i > 0:
            prev_d = dest_by_id[stops_ids[i-1]]
            dist = haversine(prev_d["lat"], prev_d["lng"], d["lat"], d["lng"])
            total_dist += dist
            # Avg city speed ~18 km/h + stop dwell => ~3.5 min/km
            seg_min = max(2, int(round(dist * 3.5)))
            cum_min += seg_min
        stop_id = f"{line_id}_dir0_stop_{i+1}"
        stops_A.append((stop_id, d["name"], d["gujaratiName"], s_id, d["lat"], d["lng"], i, cum_min))
    
    # Stops B (reverse)
    stops_B = []
    cum_min_b = 0
    rev_stops_ids = list(reversed(stops_ids))
    for i, s_id in enumerate(rev_stops_ids):
        d = dest_by_id[s_id]
        if i > 0:
            prev_d = dest_by_id[rev_stops_ids[i-1]]
            dist = haversine(prev_d["lat"], prev_d["lng"], d["lat"], d["lng"])
            seg_min = max(2, int(round(dist * 3.5)))
            cum_min_b += seg_min
        stop_id = f"{line_id}_dir1_stop_{i+1}"
        stops_B.append((stop_id, d["name"], d["gujaratiName"], s_id, d["lat"], d["lng"], i, cum_min_b))
    
    # Generate polylines
    poly_A_pts = []
    for i in range(len(stops_ids) - 1):
        d1 = dest_by_id[stops_ids[i]]
        d2 = dest_by_id[stops_ids[i+1]]
        pts = generate_road_points(d1["lat"], d1["lng"], d2["lat"], d2["lng"])
        if i > 0:
            pts = pts[1:] # avoid duplicate vertex
        poly_A_pts.extend(pts)
    
    poly_B_pts = list(reversed(poly_A_pts))
    
    # Frequencies
    peak_freq = random.choice([8, 10, 12])
    mid_freq = random.choice([15, 18, 20])
    night_freq = random.choice([25, 30])
    
    routes_code += f"""  BusLine(
    id: '{line_id}',
    routeNumber: '{route_num}',
    colorValue: {hex(line["color"])},
    terminalA: '{termA_name}',
    terminalB: '{termB_name}',
    viaText: '{line["via"]}',
    distanceKm: {round(total_dist, 2)},
    peakFrequencyMinutes: {peak_freq},
    middayFrequencyMinutes: {mid_freq},
    nightFrequencyMinutes: {night_freq},
    firstTripMinutes: 345, // 05:45 AM
    lastTripMinutes: 1380, // 11:00 PM
    stopsA: [
"""
    for s in stops_A:
        routes_code += f"""      BusStop(id: '{s[0]}', name: '{s[1]}', gujaratiName: '{s[2]}', destinationId: '{s[3]}', latitude: {s[4]}, longitude: {s[5]}, stopSequence: {s[6]}, minutesFromOrigin: {s[7]}),\n"""
    routes_code += "    ],\n    stopsB: [\n"
    for s in stops_B:
        routes_code += f"""      BusStop(id: '{s[0]}', name: '{s[1]}', gujaratiName: '{s[2]}', destinationId: '{s[3]}', latitude: {s[4]}, longitude: {s[5]}, stopSequence: {s[6]}, minutesFromOrigin: {s[7]}),\n"""
    routes_code += "    ],\n    polylineA: [\n"
    for p in poly_A_pts:
        routes_code += f"      LatLng({p[0]}, {p[1]}),\n"
    routes_code += "    ],\n    polylineB: [\n"
    for p in poly_B_pts:
        routes_code += f"      LatLng({p[0]}, {p[1]}),\n"
    routes_code += "    ],\n  ),\n"

routes_code += """];

BusLine? findBusLineById(String id) {
  for (final l in vadodaraBusLines) {
    if (l.id == id) return l;
  }
  return null;
}

BusLine? findBusLineByRouteNumber(String num) {
  for (final l in vadodaraBusLines) {
    if (l.routeNumber.toLowerCase() == num.toLowerCase()) return l;
  }
  return null;
}
"""

with open("lib/data/routes_data.dart", "w", encoding="utf-8") as f:
    f.write(routes_code)

print("Saved lib/data/routes_data.dart")

# Generate Fleet of 125+ buses
# Distinct Indian/Gujarati driver & conductor names
drivers = [
    "Ramesh Patel", "Bhavin Solanki", "Dharmesh Shah", "Nilesh Parmar", "Paresh Joshi",
    "Haresh Rathod", "Ketan Vankar", "Mahesh Baria", "Pravin Chauhan", "Vikram Jadeja",
    "Mukesh Prajapati", "Jayesh Thakor", "Sanjay Makwana", "Bharat Dabhi", "Girish Vaghela",
    "Ashok Panchal", "Naresh Soni", "Dipak Mistry", "Rajesh Dave", "Kamlesh Trivedi",
    "Chetan Bhatt", "Vijay Rawal", "Anil Rohit", "Sunil Solanki", "Hitesh Padhiyar"
]
conductors = [
    "Jitendra Vaghela", "Sunil Rana", "Alkesh Machhi", "Govind Tadvi", "Pankaj Vasava",
    "Harish Nayak", "Mohan Kharadi", "Raju Bhil", "Dilip Baria", "Sachin Mali",
    "Nitin Raval", "Prashant Vyas", "Kishore Suthar", "Shailesh Luhar", "Manoj Darji",
    "Jagdish Kumbhar", "Vasant Salat", "Arvind Goswami", "Bipin Sadhu", "Vinod Giri"
]

fleet_code = """// Generated authentic Vadodara Bus Fleet (125+ Buses)
import '../models/bus.dart';
import '../models/seat.dart';

List<Seat> createSeatsForType(BusType type) {
  final seats = <Seat>[];
  final isAc = type == BusType.acElectric;
  final rowCount = isAc ? 7 : 8; // 28 seats for AC, 32 for Non-AC
  int seatNum = 1;

  for (int r = 1; r <= rowCount; r++) {
    for (int col = 0; col < 4; col++) {
      SeatCategory cat = SeatCategory.general;
      // Front row: Accessible / Senior
      if (r == 1) {
        cat = SeatCategory.accessible;
      }
      // Rows 2 & 3: Women reserved
      else if (r == 2 || r == 3) {
        cat = SeatCategory.women;
      }
      seats.add(Seat(
        number: seatNum++,
        row: r,
        column: col,
        category: cat,
        status: SeatStatus.free,
      ));
    }
  }
  return seats;
}

final List<Bus> vadodaraFleet = [
"""

fleet_count = 0
# Distribute 128 buses across the 41 lines
# Bus types: ~35% AC Electric, ~45% CNG Non-AC, ~20% City Non-AC Diesel
bus_types = [
    "acElectric",
    "cngNonAc",
    "cngNonAc",
    "dieselNonAc"
]

# Serial sequence for Gujarat number plates
# Vadodara RTO code: GJ-06
series_letters = ["AX", "AZ", "BT", "BZ", "CF", "CR", "CX", "EA", "EB", "EY"]
plate_num_seq = 1011

for line_idx, line in enumerate(lines_spec):
    # Busy routes get 4-5 buses, standard get 3 buses
    is_hero = line["num"] in ["1", "2", "3", "4A", "5", "6", "10", "12", "25", "27", "27A", "31", "45B"]
    num_buses = 5 if is_hero else 3
    
    for b_idx in range(num_buses):
        fleet_count += 1
        bus_id = f"bus_{fleet_count:03d}"
        series = series_letters[(fleet_count // 14) % len(series_letters)]
        plate = f"GJ-06-{series}-{plate_num_seq}"
        plate_num_seq += 7
        
        btype = bus_types[(line_idx + b_idx) % len(bus_types)]
        btype_enum_str = f"BusType.{btype}"
        capacity = 28 if btype == "acElectric" else 32
        
        driver = drivers[(fleet_count * 3) % len(drivers)]
        conductor = conductors[(fleet_count * 7) % len(conductors)]
        avatar_seed = f"avatar_{fleet_count % 8}"
        
        fleet_code += f"""  Bus(
    id: '{bus_id}',
    plateNumber: '{plate}',
    lineId: 'line_{line["num"].lower()}',
    routeNumber: '{line["num"]}',
    type: {btype_enum_str},
    driverName: '{driver}',
    driverAvatar: '{avatar_seed}',
    conductorName: '{conductor}',
    capacity: {capacity},
    seats: createSeatsForType({btype_enum_str}),
  ),
"""

fleet_code += """];

Bus? findBusById(String id) {
  for (final b in vadodaraFleet) {
    if (b.id == id) return b;
  }
  return null;
}
"""

with open("lib/data/fleet_data.dart", "w", encoding="utf-8") as f:
    f.write(fleet_code)

print(f"Saved lib/data/fleet_data.dart ({fleet_count} buses)")

# Generate Popular Pairs (50+ pairs)
popular_pairs = [
    ("manjalpur", "railway_station", "Manjalpur ↔ Railway Station"),
    ("akota", "sayajigunj", "Akota ↔ Sayajigunj"),
    ("gotri", "alkapuri", "Gotri ↔ Alkapuri"),
    ("waghodia_road", "railway_station", "Waghodia Road ↔ Railway Station"),
    ("manjalpur", "alkapuri", "Manjalpur ↔ Alkapuri"),
    ("akota", "railway_station", "Akota ↔ Railway Station"),
    ("gotri", "railway_station", "Gotri ↔ Railway Station"),
    ("parul_university", "railway_station", "Parul University ↔ Railway Station"),
    ("airport", "railway_station", "Airport ↔ Railway Station"),
    ("fatehgunj", "railway_station", "Fatehgunj ↔ Railway Station"),
    ("karelibaug", "railway_station", "Karelibaug ↔ Railway Station"),
    ("makarpura", "railway_station", "Makarpura ↔ Railway Station"),
    ("subhanpura", "alkapuri", "Subhanpura ↔ Alkapuri"),
    ("sama", "railway_station", "Sama ↔ Railway Station"),
    ("tarsali", "railway_station", "Tarsali ↔ Railway Station"),
    ("chhani", "railway_station", "Chhani ↔ Railway Station"),
    ("ms_university", "manjalpur", "MS University ↔ Manjalpur"),
    ("ms_university", "gotri", "MS University ↔ Gotri"),
    ("bhayli", "railway_station", "Bhayli ↔ Railway Station"),
    ("vasna", "alkapuri", "Vasna ↔ Alkapuri"),
    ("tandalja", "railway_station", "Tandalja ↔ Railway Station"),
    ("atladara", "railway_station", "Atladara ↔ Railway Station"),
    ("dandia_bazaar", "alkapuri", "Dandia Bazaar ↔ Alkapuri"),
    ("mandvi", "railway_station", "Mandvi ↔ Railway Station"),
    ("nyay_mandir", "alkapuri", "Nyay Mandir ↔ Alkapuri"),
    ("panigate", "railway_station", "Panigate ↔ Railway Station"),
    ("ajwa_road", "railway_station", "Ajwa Road ↔ Railway Station"),
    ("gorwa", "railway_station", "Gorwa ↔ Railway Station"),
    ("inorbit_mall", "railway_station", "Inorbit Mall ↔ Railway Station"),
    ("race_course", "sayajigunj", "Race Course ↔ Sayajigunj"),
    ("sevasi", "alkapuri", "Sevasi ↔ Alkapuri"),
    ("kalali", "sayajigunj", "Kalali ↔ Sayajigunj"),
    ("vadsar", "railway_station", "Vadsar ↔ Railway Station"),
    ("danteshwar", "sayajigunj", "Danteshwar ↔ Sayajigunj"),
    ("pratapnagar", "alkapuri", "Pratapnagar ↔ Alkapuri"),
    ("new_vip_road", "railway_station", "New VIP Road ↔ Railway Station"),
    ("harni", "sayajigunj", "Harni ↔ Sayajigunj"),
    ("nizampura", "sayajigunj", "Nizampura ↔ Sayajigunj"),
    ("navayard", "sayajigunj", "Navayard ↔ Sayajigunj"),
    ("ssg_hospital", "gotri", "SSG Hospital ↔ Gotri"),
    ("kala_ghoda", "manjalpur", "Kala Ghoda ↔ Manjalpur"),
    ("padra_road", "railway_station", "Padra Road ↔ Railway Station"),
    ("vadodara_gidc", "railway_station", "Makarpura GIDC ↔ Railway Station"),
    ("manjusar", "railway_station", "Manjusar GIDC ↔ Railway Station"),
    ("waghodia", "sayajigunj", "Waghodia ↔ Sayajigunj"),
    ("gotri", "sama", "Gotri ↔ Sama"),
    ("manjalpur", "gotri", "Manjalpur ↔ Gotri"),
    ("akota", "karelibaug", "Akota ↔ Karelibaug"),
    ("tarsali", "gotri", "Tarsali ↔ Gotri"),
    ("fatehpura", "sayajigunj", "Fatehpura ↔ Sayajigunj"),
    ("lalbaug", "alkapuri", "Lalbaug ↔ Alkapuri"),
    ("makarpura", "chhani", "Makarpura ↔ Chhani"),
    ("sama", "makarpura", "Sama ↔ Makarpura")
]

popular_code = """// Top popular route pairs in Vadodara
class PopularRoutePair {
  final String fromDestinationId;
  final String toDestinationId;
  final String label;

  const PopularRoutePair({
    required this.fromDestinationId,
    required this.toDestinationId,
    required this.label,
  });
}

final List<PopularRoutePair> popularRoutePairs = [
"""
for p in popular_pairs:
    popular_code += f"""  PopularRoutePair(fromDestinationId: '{p[0]}', toDestinationId: '{p[1]}', label: '{p[2]}'),\n"""
popular_code += "];\n"

with open("lib/data/popular_pairs_data.dart", "w", encoding="utf-8") as f:
    f.write(popular_code)

print(f"Saved lib/data/popular_pairs_data.dart ({len(popular_pairs)} pairs)")

# Fare config
fare_config_code = """// Vadodara City Bus Fare Configuration (based on VMC/VTCOS stage tariff)
import 'dart:math';

class FareConfig {
  // Base non-AC fare: ₹7 for first 2 km, then ₹1.8 per km
  static const double baseNonAcFare = 7.0;
  static const double perKmNonAc = 1.8;

  // Base AC Electric fare: ₹12 for first 2 km, then ₹2.8 per km
  static const double baseAcFare = 12.0;
  static const double perKmAc = 2.8;

  // Calculates exact fare in whole rupees for journey distance
  // Produces realistic odd numbers like ₹18, ₹27, ₹37, ₹55
  static int calculateFare({
    required double distanceKm,
    required bool isAc,
  }) {
    final dist = max(1.0, distanceKm);
    double fare;
    if (isAc) {
      fare = baseAcFare + (dist - 1.0) * perKmAc;
    } else {
      fare = baseNonAcFare + (dist - 1.0) * perKmNonAc;
    }
    // Round to whole rupees
    int rounded = fare.round();
    // Ensure minimum fares
    if (isAc && rounded < 15) rounded = 15;
    if (!isAc && rounded < 8) rounded = 8;
    return rounded;
  }

  // Pass pricing logic (Section 8.3)
  // Daily rate = round-trip fare for distance with discount
  // Student concession = 50% extra discount
  static int calculatePassPrice({
    required double distanceKm,
    required bool isAc,
    required int durationDays, // 30, 45, 60, 90
    required bool isStudent,
  }) {
    final singleFare = calculateFare(distanceKm: distanceKm, isAc: isAc);
    final dailyRoundTrip = singleFare * 2;

    // Discount percentage based on duration
    double passDiscountFactor;
    switch (durationDays) {
      case 30:
        passDiscountFactor = 0.80; // 20% discount on regular days
        break;
      case 45:
        passDiscountFactor = 0.75; // 25% discount
        break;
      case 60:
        passDiscountFactor = 0.70; // 30% discount
        break;
      case 90:
        passDiscountFactor = 0.65; // 35% discount
        break;
      default:
        passDiscountFactor = 0.80;
    }

    // Assume 24 travel days per month of pass validity
    final effectiveDays = (durationDays * 0.80).round();
    double total = dailyRoundTrip * effectiveDays * passDiscountFactor;

    if (isStudent) {
      total = total * 0.50; // 50% student discount
    }

    return (total / 10).round() * 10; // Clean rounded pass amount
  }
}
"""

with open("lib/core/constants/fare_config.dart", "w", encoding="utf-8") as f:
    f.write(fare_config_code)

print("Saved lib/core/constants/fare_config.dart")

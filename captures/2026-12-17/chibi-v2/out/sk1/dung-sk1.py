"""SK1. Render analysis guides and export the measured and proposed skeletons."""
from pathlib import Path
from math import atan2, degrees, dist
import json

from PIL import Image, ImageDraw, ImageFont

OUT = Path(__file__).resolve().parent
SOURCE = OUT.parent
BRIEF_DIR = SOURCE.parent
ROOT = OUT.parents[4]

AVATAR = {
    'nam': {
        'chinh_dien': 'chinh-dien-nam-ao-phong.png',
        'joint': {
            'so': (600, 200), 'cam': (600, 702), 'co': (600, 751),
            'vai_trai': (451, 810), 'vai_phai': (746, 810),
            'khuyu_trai': (393, 971), 'khuyu_phai': (803, 970),
            'co_tay_trai': (386, 1109), 'co_tay_phai': (807, 1110),
            'dau_ngon_trai': (394, 1223), 'dau_ngon_phai': (799, 1223),
            'hong_trai': (533, 1090), 'hong_phai': (666, 1090),
            'goi_trai': (522, 1286), 'goi_phai': (676, 1286),
            'co_chan_trai': (511, 1442), 'co_chan_phai': (684, 1442),
            'de_trai': (486, 1560), 'de_phai': (712, 1560),
            'eo': (599, 1020), 'day_quan': (599, 1137)
        },
        'head': {
            'chan_toc_giua': (600, 509), 'mui_lon_toc_giua': (600, 527),
            'trong_trai': (529, 552.5), 'trong_phai': (671.5, 552.5),
            'song_mui': (600, 579), 'mieng': (600, 634),
            'dinh_tai_trai': (435, 532), 'dinh_tai_phai': (760, 532),
            'dai_tai_trai': (451, 632), 'dai_tai_phai': (741, 632),
            'may_trai': (516, 472), 'may_phai': (687.5, 471),
        },
        'zones': {'non': [315, 45, 575, 710], 'kinh': [390, 467, 420, 165],
                  'toc': [290, 140, 620, 970], 'mat': [466, 575, 270, 102],
                  'mat_trai': [463, 467, 116, 139], 'mat_phai': [625, 467, 116, 139]},
        'vai_ngoai_y795': [433, 765], 'eo_y1010': [482, 716], 'hong_y1100': [471, 728],
        'ao_ba_lo': {
            'chinh_dien': 'chinh-dien-nam-ba-lo.png',
            'override_joints': {'co': [600, 757], 'vai_trai': [450, 810], 'vai_phai': [745, 810]},
            'vai_ngoai_y795': [433, 763], 'eo_y1010': [482, 716], 'hong_y1100': [471, 728],
        }
    },
    'nu': {
        'chinh_dien': 'chinh-dien-nu.png',
        'joint': {
            'so': (600, 200), 'cam': (600, 701), 'co': (600, 751),
            'vai_trai': (459, 806), 'vai_phai': (740, 806),
            'khuyu_trai': (429, 970), 'khuyu_phai': (771, 969),
            'co_tay_trai': (400, 1124), 'co_tay_phai': (801, 1124),
            'dau_ngon_trai': (400, 1229), 'dau_ngon_phai': (802, 1229),
            'hong_trai': (534, 1091), 'hong_phai': (666, 1091),
            'goi_trai': (530, 1294), 'goi_phai': (670, 1294),
            'co_chan_trai': (524, 1440), 'co_chan_phai': (675, 1441),
            'de_trai': (520, 1560), 'de_phai': (681, 1560),
            'eo': (600, 1021), 'day_quan': (600, 1143)
        },
        'head': {
            'chan_toc_giua': (600, 484),
            'trong_trai': (530, 548.5), 'trong_phai': (672.5, 549),
            'song_mui': (600, 578), 'mieng': (600, 635),
            'dinh_tai_trai': (442, 542), 'dinh_tai_phai': (750, 542),
            'dai_tai_trai': (458, 632), 'dai_tai_phai': (735, 632),
            'may_trai': (509, 449), 'may_phai': (690, 449)
        },
        'zones': {'non': [310, 45, 585, 710], 'kinh': [405, 445, 390, 175],
                  'toc': [285, 145, 630, 970], 'mat': [467, 578, 266, 100],
                  'mat_trai': [436, 444, 141, 160], 'mat_phai': [622, 444, 141, 160]},
        'vai_ngoai_y795': [447, 751], 'eo_y1010': [507, 696], 'hong_y1100': [443, 757],
    },
}

AVATAR_ZONES = {'ao': [20, 716, 1160, 1024], 'canh': [20, 555, 1160, 920],
                'cam_tay_dao_cu_ao': [310, 175, 580, 551],
                'co_ao_overlap': [542, 716, 116, 38], 'trang_tri_mat': [391, 450, 421, 230]}
AVATAR_LAYERS = ['canh', 'non_sau', 'toc_sau', 'ao', 'dau_co', 'trang_tri_mat',
                 'mat_mac_dinh_hoac_bieu_cam', 'long_trang_mi', 'trong_nhuom',
                 'diem_sang', 'long_may', 'kinh', 'toc_truoc', 'non_truoc']

UPPER = [('co', 'hong'), ('vai', 'khuyu'), ('khuyu', 'co_tay'),
         ('hong', 'goi'), ('goi', 'co_chan'), ('co_chan', 'mui_giay')]
AVATAR_BONES = [('vai', 'khuyu'), ('khuyu', 'co_tay'), ('hong', 'goi'), ('goi', 'co_chan')]

# The four drawings on each approved sheet, in drawing order: kneel, crawl A/B, hold.
# xy stays in the untouched 2172x724 source. Shoulder/hip centres are projected, far-side centres estimated.
POSES = {
 'nam': [
   {"crop": (48, 99, 342, 599), "head": ((193, 142), (249, 340), (265, 277), (230, 347)),
    "near": ((153,384),(134,447),(163,479),(203,478),(179,541),(127,536),(91,568)),
    "far": ((240,388),(266,440),(281,479),(242,478),(280,541),(236,553),(209,565))},
   {"crop": (376, 249, 893, 594), "head": ((748, 291), (807, 494), (819, 429), (739, 486)),
    "near": ((661,477),(620,531),(661,555),(562,471),(526,538),(453,536),(414,568)),
    "far": ((722,482),(774,534),(817,557),(585,486),(553,550),(477,550),(447,570))},
   {"crop": (944, 258, 1530, 595), "head": ((1347, 300), (1402, 498), (1409, 435), (1329, 490)),
    "near": ((1302,507),(1274,552),(1335,550),(1163,465),(1177,526),(1123,548),(1105,565)),
    "far": ((1373,505),(1401,545),(1460,558),(1166,481),(1070,527),(1006,535),(980,561))},
   {"crop": (1587, 260, 2116, 598), "head": ((1951, 301), (2017, 494), (2026, 432), (1949, 491)),
    "near": ((1907,517),(1868,552),(1978,529),(1800,523),(1714,539),(1655,540),(1621,569)),
    "far": ((1940,520),(1979,551),(2046,532),(1805,536),(1720,553),(1672,548),(1639,570))},
 ],
 'nu': [
   {"crop": (51, 100, 362, 607), "head": ((194, 146), (251, 356), (287, 292), (231, 364)),
    "near": ((154,407),(144,464),(174,500),(202,493),(179,552),(129,546),(96,579)),
    "far": ((247,402),(276,456),(286,499),(250,497),(284,556),(238,564),(202,582))},
   {"crop": (384, 252, 916, 607), "head": ((751, 295), (813, 510), (835, 444), (751, 501)),
    "near": ((650,501),(621,545),(658,570),(566,489),(524,552),(457,547),(422,580)),
    "far": ((738,501),(778,548),(813,571),(588,505),(550,563),(471,556),(451,579))},
   {"crop": (950, 262, 1533, 609), "head": ((1346, 301), (1406, 513), (1424, 448), (1338, 508)),
    "near": ((1299,527),(1277,572),(1333,568),(1161,481),(1178,543),(1121,561),(1110,580)),
    "far": ((1384,525),(1408,559),(1461,572),(1172,499),(1072,542),(1009,548),(986,574))},
   {"crop": (1590, 258, 2116, 608), "head": ((1947, 299), (2018, 511), (2037, 449), (1948, 497)),
    "near": ((1909,530),(1874,565),(1980,542),(1798,537),(1714,554),(1656,553),(1624,579)),
    "far": ((1947,531),(1981,566),(2045,545),(1806,549),(1727,566),(1674,559),(1644,585))},
 ],
}
POSE_NAMES = ['quy_cho', 'bo_a', 'bo_b', 'nam_cam']
LANDMARK_ORDER = ('vai', 'khuyu', 'co_tay', 'hong', 'goi', 'co_chan', 'mui_giay')
CONCEPT_FACE = {
 'nam': {'chan_toc': (255, 241), 'mi_tren': (267, 253), 'mi_duoi': (266, 299),
         'trong': (265, 277), 'song_mui': (297, 286), 'mieng': (271, 317),
         'ma': (280, 303), 'may': (260, 244), 'tai_goi_y': (181, 299),
         'eye_box': [236,252,44,48], 'iris_box':[253,258,26,41]},
 'nu': {'chan_toc': (283, 247), 'mi_tren': (284, 266), 'mi_duoi': (287, 314),
        'trong': (287, 292), 'song_mui': (303, 301), 'mieng': (290, 331),
        'ma': (254, 316), 'may': (283, 249), 'tai_goi_y': (190, 306),
        'eye_box': [253,266,52,48], 'iris_box':[275,272,23,42]},
}
SIDE_XY = {'trong': [922,790], 'tai': [605,862], 'co': [700,1060], 'so': [636,366],
           'cam': [899,1098]}
SIDE_DETAILS = {
 'nam': {'chan_toc':[883,655], 'may':[904,668], 'song_mui':[1040,823], 'mieng':[944,938],
         'ma':[978,885], 'eye_box':[812,699,163,177], 'iris_box':[878,720,96,152]},
 'nu': {'chan_toc':[908,633], 'may':[908,640], 'song_mui':[978,821], 'mieng':[932,926],
        'ma':[807,874], 'eye_box':[804,699,181,167], 'iris_box':[880,720,80,146]},
}
POSES_FILE = {'nam': 'dang-tran-nam-B.png', 'nu': 'dang-tran-nu.png'}

# Additional silhouettes refer to actual atlas lanes. These are drawing guides, not engine rotations.
# Units below already share feet origin with the current MB-19/21 bodies.
ADDITIONAL_POSES = {
 'nam_cho': {
  'source': 'equipment/style_b_art.gd GROUND_FRAMES[0] + fit/body_ground_0.png; shoulder/limbs visual estimate',
  'co': (4,-14.58),
  'near': ((2,-9),(-1,-2),(8,-1),(-8,-8),(-10,-2),(-21,-3),(-24,-0.5)),
  'far': ((4,-8),(5,-2),(12,-1),(-9,-7),(-12,-2),(-20,-4),(-23,-1)),
 },
 'than_cam_sung': {
  'source': 'StyleB.shoulder() + fixed_pose/HandLayer.ban_ngam; elbow lies below reach line; reuse prone legs',
  'co': (4,-14.58),
  'near': ((3.49,-5.75),(8,-10.35),(15.03,-5.09),(-8,-5),(-15,-3),(-23,-3),(-27,-1)),
  'far': ((2,-6.6),(7.2,-9.6),(13.7,-4.65),(-9,-4),(-16,-3),(-23,-4),(-27,-1)),
 },
 'nem_nua': {
  'source': 'MB-21 hand_layer.json poses.0.nua + nem_ngam_nua; approximate joint construction over silhouette',
  'co': (3.25,-15.9),
  'near': ((3,-11),(7,-5.5),(15,-10.2),(-7,-7),(-9,-2),(-15,-4),(-20,-1)),
  'far': ((2,-11),(3,-5),(10,-8),(-9,-7),(-12,-2),(-16,-5),(-20,-1)),
 },
 'nem_quy': {
  'source': 'MB-21 hand_layer.json poses.0.quy + nem_lay_da_1; approximate covered joints',
  'co': (-10.074,-24.65),
  'near': ((-7,-21),(-3,-16),(8,-11),(-6,-10),(-5,-2),(-14,-4),(-20,-1)),
  'far': ((-8,-21),(-6,-15),(1,-12),(-8,-10),(-8,-2),(-15,-5),(-19,-1)),
 },
}
PLAY = {960: {'screen_rect':[109,261,173,306], 'crop':[95,257,183,309], 'height':45},
        640: {'screen_rect':[73,174,118,204], 'crop':[64,171,125,207], 'height':30}}

def round2(n):
    return round(n, 2)

def as_json(path, data):
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + '\n')

def lengths(points, H, legs=True):
    names = UPPER if legs else AVATAR_BONES
    found = {}
    for start, end in names:
        if start in points and end in points:
            value = dist(points[start], points[end])
            found[f'{start}_{end}'] = {'length': round2(value), 'H': round(value/H, 4)}
    return found

def angle(a,b):
    return degrees(atan2(b[1]-a[1],b[0]-a[0]))

def diff_angle(a,b):
    return (a-b+180)%360-180

def angular_pose(points):
    axes={f'{a}_{b}':angle(points[a],points[b]) for a,b in UPPER}
    return {
        'segment_global_deg': {k: round2(v) for k,v in axes.items()},
        'joint_delta_deg': {
            'vai':round2(diff_angle(axes['vai_khuyu'],axes['co_hong'])),
            'khuyu':round2(diff_angle(axes['khuyu_co_tay'],axes['vai_khuyu'])),
            'hong':round2(diff_angle(axes['hong_goi'],-180+axes['co_hong'])),
            'goi':round2(diff_angle(axes['goi_co_chan'],axes['hong_goi'])),
            'co_chan':round2(diff_angle(axes['co_chan_mui_giay'],axes['goi_co_chan'])),
        }}

def avg(a,b):return tuple(round2((x+y)/2) for x,y in zip(a,b))

def avatar_data():
    sexes={}
    a1=json.loads((BRIEF_DIR/'nv0c/khung/so-do-A1.json').read_text())
    for sex, entry in AVATAR.items():
        j=entry['joint']
        h=j['cam'][1]-j['so'][1]
        head={**entry['head'],'so':j['so'],'cam':j['cam'],'co':j['co'],
              'cau_kinh':avg(entry['head']['trong_trai'],entry['head']['trong_phai']),
              'neo_non':(600, min(entry['head']['may_trai'][1], entry['head']['may_phai'][1])),
              'goc_lop_px':[0,0], 'ti_le':[1,1]}
        def by_side(variant):
            return {s:lengths({k:variant[f'{k}_{s}'] for k in LANDMARK_ORDER[:-1]},h,False)
                    for s in ('trai','phai')}
        a1j=a1[sex]['khop_px']
        common={'so':'dinh_so','cam':'cam','co':'day_co','eo':'eo'}
        common.update({k+'_'+s:k+'_'+s for k in LANDMARK_ORDER[:-1]+('dau_ngon',)
                       for s in ('trai','phai')})
        delta={k:tuple(round2(v-r) for v,r in zip(j[k],a1j[v1])) for k,v1 in common.items()}
        item={'source':f"../nv0d/{entry['chinh_dien']}",'H_px':h,'joints_px':j,
              'bones':by_side(j),'head_anchors_px':head,'draw_zones_xywh':{**AVATAR_ZONES,**entry['zones']},
              'delta_A1_projected_joints_px':delta,
              'sections':{k:v for k,v in entry.items() if '_y' in k}}
        if 'ao_ba_lo' in entry:
            tank=entry['ao_ba_lo']
            points={**j,**tank['override_joints']}
            item['ao_ba_lo']={**tank, 'joints_px':points, 'co_khop_dau_px':j['co'], 'co_ao_measured_px':points['co'], 'bones':by_side(points),
                             'delta_A1_projected_joints_px':{
                                 k:tuple(round2(v-r) for v,r in zip(points[k],a1j[v1]))
                                 for k,v1 in common.items()}}
        sexes[sex]=item
    return {
        'id':'SD-11 · MB-22 · SK1 · A1.1 proposal', 'status':'gate_A', 'canvas_px':[1200,1800],
        'axes':'top-left origin, x right, y down; left/right refer to the image',
        'confidence':{'direct':'visible outline, seams, alpha contact row, or NV0e facial proxy',
                      'estimated':'bone centres under fabric, female crotch, dim ears under hair, nose',
                      'head_anchors':'NV0e V3: iris outlines, eyebrow alpha bounds and estimated ear contours. Skull, jaw and neck use the fixed SK1 sockets.'},
        'order_back_to_front':AVATAR_LAYERS,
        'rules':{'fullface_hides':['toc_sau','toc_truoc','trang_tri_mat','mat_mac_dinh_hoac_bieu_cam','long_trang_mi',
                                 'trong_nhuom','diem_sang','long_may','kinh'],
                 'set_visible_order':['canh','set'],
                 'facial_slot':'avatar and portrait only; default smile restored on empty slot',
                 'weapon':'avatar props belong to Ao; clip by protected face before final validation',
                 'default_floor_y':1560,
                 'fixed':'head canvas, neck socket, and face anchors; default length references per sex',
                 'flexible':'costume silhouette and pose below neck; right/left lengths are projected references'},
        'sexes':sexes,
    }

def battle_data():
    all_concepts={}
    for sex in POSES:
        items={}
        for name,item in zip(POSE_NAMES,POSES[sex]):
            co=item['head'][-1]
            H=item['head'][1][1]-item['head'][0][1]
            side_data={}
            for key in ('near','far'):
                pts={'co':co,**dict(zip(LANDMARK_ORDER,item[key]))}
                side_data[key]={'points_px':pts,'projected_lengths':lengths(pts,H),**angular_pose(pts)}
            items[name]={
                'crop_xyxy':item['crop'],
                'head_px':dict(zip(('so','cam','trong','co'),item['head'])),
                'H_px':H, 'ground_y_px': item['ground'],
                'silhouette_height_px':item['silhouette_h'], 'sides':side_data,
                'head_lean_deg_from_up':round2(angle(co, item['head'][0])+90),
            }
        all_concepts[sex]={'source':f'../nv0/{POSES_FILE[sex]}','poses':items,'face_points_from_quy_cho_px':CONCEPT_FACE[sex]}
    stage={}
    for name, spec in ADDITIONAL_POSES.items():
        body={}
        for s in ('near','far'):
            pts={'co':spec['co'],**dict(zip(LANDMARK_ORDER,spec[s]))}
            body[s]={'points_world':pts,'projected_lengths':lengths(pts,33), **angular_pose(pts)}
        stage[name]={'source':spec['source'],'sides':body}
    data=json.loads((ROOT/'art/equipment/body/chuan/hand/hand_layer.json').read_text())
    catalog=json.loads((ROOT/'equipment/catalog.json').read_text())
    all_weapons = next(v for k,v in catalog['slots'].items() if k=='weapon')
    launch={w['item_id']:w['hold']['launch_point'] for w in all_weapons if 'launch_point' in w.get('hold',{})}
    target_neck=(4,-14.58)
    arm_world=(60.75/(520-203))*.24
    runtime_H=732*(448-115)*.29/694*1.35*.24
    norm_ranges={}
    for a,b in [('co','hong'),*AVATAR_BONES,('co_chan','mui_giay')]:
        key=f'{a}_{b}'
        pool=[one['poses'][name]['sides']['near']['projected_lengths'][key]['H']
              for one in all_concepts.values() for name in POSE_NAMES]
        norm_ranges[key]=[min(pool),max(pool)]
    candidate_map={'quy_cho':('concept_quy_cho','optional'), 'bo_a':('concept_bo_a','ground 1'),
                   'bo_b':('concept_bo_b','ground 2'), 'nam_cam':('concept_nam_cam','construction only; use than_cam_sung or throw strip'),
                   **{k:(k,'uses current runtime poses or guides') for k in stage}}
    t3r_path=BRIEF_DIR/'nv2/khung/so-do-T3r.json'
    t3r=json.loads(t3r_path.read_text())
    return {
        'id':'SD-11 · MB-22 · SK1 · battle', 'status':'gate_A', 'source_canvas_px':[2172,724],
        'axes':'x right, y down. Global angles clockwise from +x. Locals use successive segment frames; hip relative to reversed torso.',
        'confidence':'2D projected sketches; parts under costume and far limbs estimated; atlas data authoritative for runtime',
        'concepts':all_concepts, 'concept_projected_range_H':norm_ranges,
        'concept_manikin_H': {
            'co_hong':.70, 'vai_khuyu':.30, 'khuyu_co_tay':.24, 'hong_goi':.37,
            'goi_co_chan':.29, 'co_chan_mui_giay':.19,
            'use':'rounded NV0 comparison only; use approved T3r for new battle bodies',
        },
        'nv0_comparison_and_runtime_guides':candidate_map,'runtime_construction_poses':stage,
        'T3r_body_reference': {
            'source':'../../nv2/khung/so-do-T3r.json',
            'status':'chosen body direction for NV2a; NV0 angles above are SK1 comparisons',
            'body_leg_factor':t3r['he_so_rut'],
            'H':t3r['don_vi'],
            'lengths_H':t3r['xuong'],
            'pose_names':list(t3r['dang']),
            'pose_angles_deg':t3r['dang'],
            'joints_H':t3r['khop_H'],
            'head_height_H':{k:v['dinh_dau_H'] for k,v in t3r['kiem'].items()},
            'head_height_at_play_px':{
                k:[round2(v['dinh_dau_H']*33),round2(v['dinh_dau_H']*22)]
                for k,v in t3r['kiem'].items()
            },
            'limits_body_guide':{'canvas':[1400,800],'H_px':300,'floor_y_px':700,
                                 'joints_delta_px':9,'ground_delta_px':4,
                                 'body_outline_max_out_px':12,'body_outline_max_in_px':9},
        },
        'face_side_reference':{
            'canvas_px':[1479,1464], 'H_px':732, 'fixed_anchors_px':{k:v for k,v in SIDE_XY.items() if k in ('trong','tai','co')},
            'fixed_rows_y':{'so':366,'cam':1098},'guide_anchors_px':SIDE_XY,
            'by_sex':SIDE_DETAILS,'view':'right-facing profile / three-quarter, single near eye; mirror whole stack for left',
            'expressions':['normal','blink','cry','sad'],
            'atlas_stacking':['head_skin','system_mouth','sclera_lid','tinted_iris','white_highlights','brow'],
            'face_item_avatar_only':True,
            'face_boxes_xywh':{'head':[250,340,855,771],'mouth':[840,875,205,145],
                               'eye_brow':[789,597,255,295],'glasses':[515,649,620,315]},
        },
        'layers_back_to_front':['wing','rear_hat','rear_hair','carried_weapon','far_arm','torso_and_ao',
          'held_weapon','near_arm','fingers','head_skin','system_face','eye_sclera_lid',
          'tinted_iris','white_highlights','brow','glasses_if_readable','front_hair','front_hat'],
        'frame_rules':{
            'fullface_hides':['hair','face','eyes','glasses'], 'set':['wing','authored_set_frame','combat_weapon_and_hand_as_contract'],
            'kneel_over_head':'same per-weapon override as MB-21',
            'default_idle':'nam_cho', 'decorative_ao_props_in_battle':False,
            'glasses':'normal-size if silhouette reads; reserve lens simplified side art, hide too small until replacement',
        },
        'runtime':{
            'goc_chan':[0,0], 'H_world':round(runtime_H,3), 'legacy_head_body_ratio_approx':[1,1.2],
            'hitbox_xywh_world':[-14,-42,28,42], 'FIGHTER_SIZE':[28,42],
            'ground_sink':2.0,'neck_body_world':target_neck,
            'head_seat_world':[3.52,round2(((-60.75+2)+40*(60.75/(519-271)))*.24)],
            'shoulder_hold_world':[round2(4-11*arm_world),round2(target_neck[1]+192*arm_world)],
            'arm_MB19_nominal_H':{'upper_arm':.19,'forearm':.21,'fist_reach':.35,'max_reach':.40},
            'StyleB_fallback_arm_lengths_world':{'near':[round2(dist((1190,390),(1390,415))*arm_world),
                                                        round2(dist((1690,400),(1950,415))*arm_world)],
                                                'far_scale':.92},
            'aim_fist':{k:data['frames'][k]['near_fist'] for k in ('ban_ngam','nem_ngam','nem_ngam_nua')},
            'launch_default':[31,-17], 'throw_Bay_default':[21.4,-6.6],
            'launch_from_catalog':launch, 'throw_release_MB21_pilot':data['poses']['0']['throw_release'],
            'body_poses_MB21_pilot':{k:{m:v[m] for m in ['torso','rect','neck','head_angle','back','back_angle']}
                                    for k,v in data['poses']['0'].items() if k in ('nua','quy')},
            'projected_runtime_scale': {'960x540':1,'640x360':2/3},
            'reference_screen_player_1':PLAY,
        },
    }
    return data

NAVY='#172a40'
MUTED='#486079'
PAPER='#e9eff5'
WHITE='#fcfdff'
GRID='#c6d6e3'
BLUE='#075ac4'
ORANGE='#d45c21'
PURPLE='#7849a9'
RED='#b12c47'
MINT='#158275'
FONTS='/usr/share/fonts/truetype/dejavu'
TEXT=ImageFont.truetype(f'{FONTS}/DejaVuSans.ttf',20)
SMALL=ImageFont.truetype(f'{FONTS}/DejaVuSans.ttf',16)
TAG=ImageFont.truetype(f'{FONTS}/DejaVuSans-Bold.ttf',18)
TITLE=ImageFont.truetype(f'{FONTS}/DejaVuSans-Bold.ttf',32)

def txt(d, pos, text, font=TEXT, fill=NAVY, **kw):
    d.text(pos,text,font=font,fill=fill,**kw)

def board(size,title,sub):
    im=Image.new('RGBA',size,PAPER)
    d=ImageDraw.Draw(im)
    d.rectangle((0,0,size[0],112),fill=NAVY)
    txt(d,(32,22),title,TITLE,WHITE)
    txt(d,(33,72),sub,TEXT,'#cbe5ef')
    return im

def card(im,box,name=None):
    d=ImageDraw.Draw(im)
    d.rounded_rectangle(box,radius=15,fill=WHITE,outline=GRID,width=2)
    if name:txt(d,(box[0]+18,box[1]+13),name,TAG)

def grid(d,box,step=50):
    x0,y0,x1,y1=map(round,box)
    for x in range(x0,x1+1,step):d.line((x,y0,x,y1),fill=GRID,width=1)
    for y in range(y0,y1+1,step):d.line((x0,y,x1,y),fill=GRID,width=1)

def fit_asset(im,src,box):
    image=src.copy()
    x,y,w,h=box
    image.thumbnail((w,h),Image.Resampling.LANCZOS)
    im.alpha_composite(image,(x+(w-image.width)//2,y+(h-image.height)//2))

def line(d,a,b,color,width=4):
    d.line((a,b),fill=WHITE,width=width+3)
    d.line((a,b),fill=color,width=width)

def dash(d,a,b,c=BLUE,w=2,step=14):
    length=dist(a,b)
    if length==0:return
    for n in range(0,round(length),step):
        p=n/length
        q=min(n+step*.55,length)/length
        d.line((tuple(x+(y-x)*p for x,y in zip(a,b)),
                tuple(x+(y-x)*q for x,y in zip(a,b))),fill=c,width=w)

def dot(d,p,color,r=5):
    x,y=p
    d.ellipse((x-r,y-r,x+r,y+r),fill=color,outline=WHITE,width=2)

def leader(d,point,target,name,color=BLUE,anchor='lm',font=SMALL):
    text_x, text_y=target
    if anchor=='rm':
        goal=(text_x+8,text_y)
    elif anchor=='lm':
        goal=(text_x-8,text_y)
    else:
        goal=(text_x,text_y+10)
    mid=((goal[0]+point[0])/2, goal[1])
    d.line((point,mid,goal),fill=WHITE,width=4)
    d.line((point,mid,goal),fill=color,width=2)
    dot(d,point,color,5)
    txt(d,target,name,font,color,anchor=anchor,stroke_width=2,stroke_fill=WHITE)

def crop_src(name):
    path=Path(name)
    directory=OUT if path.parts[0]=='..' else SOURCE
    return Image.open(directory/path).convert('RGBA')

def crop_pose(sex,i):
    return crop_src(Path('nv0')/POSES_FILE[sex]).crop(POSES[sex][i]['crop'])

def measure_concepts():
    for sex in POSES:
        for i, pose in enumerate(POSES[sex]):
            im=crop_pose(sex,i)
            alpha=im.getchannel('A').point(lambda a:255 if a>=128 else 0)
            px=alpha.load()
            seen=set()
            largest=[]
            for y in range(im.height):
                for x in range(im.width):
                    if not px[x,y] or (x,y) in seen:continue
                    group=[(x,y)]
                    seen.add((x,y))
                    for a,b in group:
                        for nx,ny in ((a-1,b),(a+1,b),(a,b-1),(a,b+1)):
                            if 0<=nx<im.width and 0<=ny<im.height and px[nx,ny] and (nx,ny) not in seen:
                                seen.add((nx,ny))
                                group.append((nx,ny))
                    if len(group)>len(largest):largest=group
            ys=[p[1] for p in largest]
            pose['ground']=max(ys)+1+pose['crop'][1]
            pose['silhouette_h']=max(ys)+1-min(ys)

def avatar_board(sex, spec):
    title="Nam" if sex=='nam' else "Nữ"
    im=board((1200,1800),f'Khung avatar · {title}', 'SK1 / A1.1   •   NV0d, tọa độ ảnh nguồn 1200 × 1800')
    d=ImageDraw.Draw(im)
    grid(d,(106,150,1094,1570),100)
    im.alpha_composite(crop_src(spec['source']))
    d=ImageDraw.Draw(im)
    j=spec['joints_px']
    h=spec['head_anchors_px']
    dash(d,(600,160),(600,1570),MINT,2)
    dash(d,(275,1560),(925,1560),MINT,2)
    for a,b in [('so','cam'),('cam','co')]:
        dash(d,j[a],j[b],MINT,3)
    hip=avg(j['hong_trai'],j['hong_phai'])
    line(d,j['co'],hip,BLUE)
    for side in ('trai','phai'):
        def key(k):return j[f'{k}_{side}']
        line(d,j['co'],key('vai'),BLUE)
        line(d,hip,key('hong'),BLUE)
        for a,b in [('vai','khuyu'),('khuyu','co_tay'),('co_tay','dau_ngon'),
                    ('hong','goi'),('goi','co_chan'),('co_chan','de')]:
            line(d,key(a),key(b),BLUE)
        for k in ('vai','khuyu','co_tay','dau_ngon','hong','goi','co_chan','de'):
            dot(d,key(k),BLUE,7)
    for k in ['so','cam','co','eo','day_quan']:
        dot(d,j[k],MINT,7)
    heads=[('so','Đỉnh sọ'),('chan_toc_giua','Chân tóc'),('trong_trai','Tròng trái'),
           ('song_mui','Sống mũi'),('dai_tai_trai','Dái tai trái'),('mieng','Nét cười'),
           ('cam','Cằm'),('co','Gốc cổ')]
    for (k,label),y in zip(heads,[205,456,507,550,593,636,679,721]):
        leader(d,h[k],(246,y),f'{label}  {h[k][0]:g}, {h[k][1]:g}',MINT,'rm')
    for (k,label),y in zip([('may_phai','Mép mày'),('dinh_tai_phai','Đỉnh tai'),
                           ('trong_phai','Tròng phải'),('dai_tai_phai','Dái tai')],[439,494,548,600]):
        leader(d,h[k],(945,y),f'{label}  {h[k][0]:g}, {h[k][1]:g}',MINT)
    labels={'vai':'Vai','khuyu':'Khuỷu','co_tay':'Cổ tay','dau_ngon':'Đầu ngón',
            'hong':'Hông','goi':'Gối','co_chan':'Cổ chân','de':'Đế'}
    rows={'vai':786,'khuyu':942,'co_tay':1092,'dau_ngon':1205,'hong':1049,
          'goi':1291,'co_chan':1430,'de':1543}
    for s in ('trai','phai'):
        for k,t in labels.items():
            x,y=j[k+'_'+s]
            tx,anchor=(243,'rm') if s=='trai' else (945,'lm')
            leader(d,(x,y),(tx,rows[k]),f'{t}  {x:g}, {y:g}',BLUE,anchor)
    leader(d,j['day_quan'],(945,1160),
           f"Đáy quần{' ≈' if sex=='nu' else ''}  {j['day_quan'][0]}, {j['day_quan'][1]}",PURPLE)
    if sex=='nam':
        card(im,(870,245,1168,415),"Đối chiếu áo ba lỗ")
        tank=spec['ao_ba_lo']
        raw=crop_src(Path('nv0d')/tank['chinh_dien']).crop((410,706,793,940))
        fit_asset(im,raw,(885,277,264,120))
        at=tank['override_joints']
        txt(ImageDraw.Draw(im),(886,388),f"Cổ y{at['co'][1]} · Vai x450 / 745",SMALL,MUTED)
    d=ImageDraw.Draw(im)
    card(im,(31,1613,1169,1765))
    txt(d,(52,1632),f'H = {spec["H_px"]} px  ·  Đế mặc định y1560',TAG)
    txt(d,(52,1670),'Xanh dương · xương tham chiếu dưới Áo     Xanh lục · neo đầu đo trên NV0e V3',TEXT)
    txt(d,(52,1708),'Tâm khớp dưới vải là ước lượng. Kích thước và vị trí đầu dùng chung giữa các dáng Áo cùng giới.',SMALL,MUTED)
    im.convert('RGB').save(OUT/f'chong-avatar-{sex}.png',optimize=True)

def battle_board(sex,spec):
    title="Nam" if sex=='nam' else "Nữ"
    im=board((2172,877),f'Khung trận trên concept · {title}',
          'SK1 / NV0   •   Đọc xương chiếu 2D ở tỷ lệ ảnh nguồn; góc trong JSON tính từ trục +x')
    src=crop_src(Path('nv0')/POSES_FILE[sex])
    overlays=Image.new('RGBA',src.size)
    for pose in POSES[sex]:
        box=pose['crop']
        overlays.alpha_composite(src.crop(box),box[:2])
    im.alpha_composite(overlays,(0,68))
    d=ImageDraw.Draw(im)
    names=['Quỳ chờ · đối chứng','Bò A','Bò B','Nằm cầm · concept']
    for name,key in zip(names,POSE_NAMES):
        v=spec['poses'][key]
        co=v['head_px']['co']
        root=v['head_px']['so']
        yshift=68
        shift=lambda p:(p[0],p[1]+yshift)
        x0,y0,x1,y1=v['crop_xyxy']
        floor=yshift+v['ground_y_px']
        dash(d,(x0,floor),(x1,floor),MINT,2)
        for s,c in [('far',PURPLE),('near',BLUE)]:
            pts=v['sides'][s]['points_px']
            for a,b in [('co','vai'),*UPPER]:
                pa,pb=shift(pts[a]),shift(pts[b])
                if s=='far':dash(d,pa,pb,c,3,13)
                else:line(d,pa,pb,c,4)
            for point in pts.values():dot(d,shift(point),c,7 if s=='near' else 5)
        dash(d,shift(root),shift(co),MINT,3)
        for k,point in v['head_px'].items():
            dot(d,shift(point),MINT,6)
            if key=='quy_cho':
                dy={'so':-19,'cam':-35,'co':22,'trong':-13}[k]
                pos=(x0+71,shift(point)[1]+dy) if k!='trong' else (x1+12,shift(point)[1]+dy)
                leader(d,shift(point),pos,{'so':'Sọ ≈','cam':'Cằm','trong':'Tròng','co':'Cổ ≈'}[k],MINT,
                       'rm' if k!='trong' else 'lm')
        xx=x0+7
        txt(d,(xx,715),name,TAG)
        txt(d,(xx,749),f'H {v["H_px"]} px · Hình bao {v["silhouette_height_px"]} px',TEXT,MUTED)
    txt(d,(43,816),'Xanh dương · chi gần     Tím đứt · chi xa ước lượng     Xanh lục · cổ, sọ, mắt, sàn',TEXT,MUTED)
    im.convert('RGB').save(OUT/f'chong-tran-{sex}.png',optimize=True)

ZONE_NAMES={'non':'Nón','kinh':'Kính','toc':'Tóc','canh':'Cánh','ao':'Áo','cam_tay_dao_cu_ao':'Đầu cấm'}
ZONE_COLORS={'non':'#8955b8','kinh':'#a76516','toc':'#127a6d','canh':'#3365c6','ao':'#248048','cam_tay_dao_cu_ao':'#c93050'}

def zone_board(data):
    im=board((1590,1540),'Vùng vẽ avatar · khung NV0d',
        'Hộp giới hạn đề xuất  •  px (x, y, rộng, cao)  •  Cánh ở sau đầu và Áo')
    for sex,x0 in [('nam',36),('nu',810)]:
        item=data['sexes'][sex]
        card(im,(x0,135,x0+744,1465),'Nam' if sex=='nam' else 'Nữ')
        s=.60
        y0=180
        f=lambda p:(x0+12+round(p[0]*s), y0+round(p[1]*s))
        image=crop_src(item['source']).resize((720,1080),Image.Resampling.LANCZOS)
        im.alpha_composite(image,f((0,0)))
        d=ImageDraw.Draw(im)
        for k in ['canh','ao','toc','non','kinh','cam_tay_dao_cu_ao']:
            x,y,w,h=item['draw_zones_xywh'][k]
            l,t=f((x,y))
            r,b=f((x+w,y+h))
            c=ZONE_COLORS[k]
            if k=='cam_tay_dao_cu_ao':
                shade=Image.new('RGBA',im.size)
                ImageDraw.Draw(shade).rectangle((l,t,r,b),fill=(190,33,71,22))
                im.alpha_composite(shade)
                d=ImageDraw.Draw(im)
                for a,e in [((l,t),(r,t)),((r,t),(r,b)),((r,b),(l,b)),((l,b),(l,t))]:dash(d,a,e,c,3,16)
            else:
                d.rectangle((l,t,r,b),outline=c,width=3)
        dash(d,f((20,1560)),f((1180,1560)),MINT,2)
        txt(d,f((23,1568)),'y1560 · đế bộ mặc định',SMALL,MUTED)
        for i,k in enumerate(['non','kinh','toc','canh','ao','cam_tay_dao_cu_ao']):
            x=x0+20+(i//3)*355
            y=1285+(i%3)*47
            txt(d,(x,y),ZONE_NAMES[k],TAG,ZONE_COLORS[k])
            txt(d,(x+101,y),', '.join(map(str,item['draw_zones_xywh'][k])),SMALL)
    txt(ImageDraw.Draw(im),(40,1490),'Cổ nối ở y716–754. Mảng duy nhất của Áo có thể vào vùng đầu là cổ áo tại ổ nối.',TEXT,MUTED)
    im.convert('RGB').save(OUT/'vung-ve-avatar.png',optimize=True)

def avatar_face_board(data):
    im=board((1510,1075),'Khung mặt avatar · chính diện',
             'A1.1 · NV0d  •  Vị trí thật trong canvas 1200 × 1800  •  Neo NV0e vòng 1 là mốc tạm')
    for sex,x0 in [('nam',34),('nu',775)]:
        spec=data['sexes'][sex]
        card(im,(x0,132,x0+701,1017),'Nam' if sex=='nam' else 'Nữ')
        canvas=crop_src(spec['source']).crop((296,142,905,771))
        x1,y1=x0+45,181
        d=ImageDraw.Draw(im)
        grid(d,(x1,y1,x1+609,y1+629),50)
        im.alpha_composite(canvas,(x1,y1))
        d=ImageDraw.Draw(im)
        f=lambda p:(x1+p[0]-296,y1+p[1]-142)
        anchors=spec['head_anchors_px']
        dash(d,f((600,160)),f((600,758)),MINT,2)
        for y in [200,anchors['cau_kinh'][1],anchors['cam'][1]]:
            line(d,f((340,y)),f((855,y)),MINT,2)
        for j,k in enumerate(['cam','co','so','chan_toc_giua','trong_trai','trong_phai','song_mui','mieng',
                              'may_trai','may_phai','dinh_tai_trai','dinh_tai_phai','dai_tai_trai','dai_tai_phai']):
            dot(d,f(anchors[k]),MINT if j<4 else BLUE,6)
        for k in ('mat_trai','mat_phai','mat'):
            x,y,w,h=spec['draw_zones_xywh'][k]
            d.rectangle((*f((x,y)),*f((x+w,y+h))),outline=ORANGE if k=='mat' else BLUE,width=2)
        # Coordinates beside the coloured guide are independent of the display crop.
        for col,key in enumerate(['trong_trai','trong_phai','cau_kinh']):
            xx=x0+23+col*227
            names={'trong_trai':'Tròng trái','trong_phai':'Tròng phải','cau_kinh':'Cầu kính'}
            txt(d,(xx,840),names[key],TAG,BLUE)
            txt(d,(xx,869),f'({anchors[key][0]:g}, {anchors[key][1]:g})',TEXT)
        txt(d,(x0+23,921),'Xanh dương · cửa sổ hai mắt     Cam · vùng biểu cảm mặc định',SMALL,MUTED)
        txt(d,(x0+23,960),'Nón bám mày · Kính bám hai tròng và tai · Tóc bám đỉnh sọ',SMALL,MUTED)
    im.convert('RGB').save(OUT/'khung-mat-avatar.png',optimize=True)

def side_face_board():
    im=board((1630,1180),'Skeleton mặt tiêu chuẩn · trong trận',
             'Hồ sơ nhìn phải  •  Một mắt gần; lật toàn bộ lớp khi đổi hướng  •  Mắt, tai, cổ giữ neo Model B')
    rig_head=Image.open(ROOT/'art/equipment/body/chuan/fit/head_side.png').convert('RGBA')
    for sex, x0 in [('nam',34),('nu',833)]:
        card(im,(x0,134,x0+765,1105),'Nam · Phi công B' if sex=='nam' else 'Nữ · Phi công')
        src=crop_src(Path('nv0')/POSES_FILE[sex])
        x1,y1=x0+19,192
        crop=(68,109,352,374) if sex=='nam' else (68,107,355,383)
        cp=src.crop(crop).resize(((crop[2]-crop[0]),(crop[3]-crop[1])),Image.Resampling.LANCZOS)
        im.alpha_composite(cp,(x1,y1))
        d=ImageDraw.Draw(im)
        guide=POSES[sex][0]['head']
        for (a,b),name,dy in [(guide[0],'Sọ ≈',-15),(guide[2],'Tròng',-11),(guide[1],'Cằm',9)]:
            leader(d,(x1+a-crop[0],y1+b-crop[1]),(x1+286,y1+b-crop[1]+dy),name,MINT,'lm')
        portrait=crop_src(Path('nv0')/f'chan-dung-{sex}-B.png')
        portrait=portrait.crop((90,65,949,997))
        fit_asset(im,portrait,(x0+445,188,287,270))
        d=ImageDraw.Draw(im)
        txt(d,(x0+20,474),'Concept dáng trận',TAG)
        txt(d,(x0+454,474),'Chân dung B · đối chiếu mắt',TAG)
        txt(d,(x0+21,535),'Khung gốc 1479 × 1464 · trục chuẩn bên phải',TAG)
        s=.54
        crop_box=(234,327,1148,1127)
        x2,y2=x0+107,576
        f=lambda p:(x2+s*(p[0]-crop_box[0]),y2+s*(p[1]-crop_box[1]))
        grid(d,(*f(crop_box[:2]),*f(crop_box[2:])),27)
        if rig_head.size==(1479,1464):
            base=rig_head.crop(crop_box)
            a=base.getchannel('A').point(lambda q:round(q*.36))
            base.putalpha(a)
            base=base.resize((round(base.width*s),round(base.height*s)),Image.Resampling.LANCZOS)
            im.alpha_composite(base,(x2,y2))
        d=ImageDraw.Draw(im)
        for y in [366,790,1098]:
            dash(d,f((270,y)),f((1105,y)),MINT,2)
        geom=SIDE_DETAILS[sex]
        for key,c in [('eye_box',BLUE),('iris_box',ORANGE)]:
            x,y,w,h=geom[key]
            d.rectangle((*f((x,y)),*f((x+w,y+h))),outline=c,width=2)
        for key,target,lbl in [('so',(x0+105,605),'Sọ y366'),('tai',(x0+112,849),'Tai 605, 862'),
                               ('co',(x0+129,969),'Cổ 700, 1060'),('trong',(x0+588,814),'Mắt 922, 790'),
                               ('cam',(x0+591,997),'Cằm y1098')]:
            leader(d,f(SIDE_XY[key]),target,lbl,MINT,'rm' if key in ('so','tai','co') else 'lm')
        for key in ['chan_toc','may','song_mui','mieng','ma']:
            dot(d,f(geom[key]),PURPLE)
        txt(d,(x0+24,1045),'Xanh lam · lòng trắng và mi    Cam · vùng tròng    Tím · nét mặt B',SMALL,MUTED)
    txt(ImageDraw.Draw(im),(36,1132),'Đầu nền xám là khung Model B đang chạy. Ô màu là vùng vẽ đề xuất cho mặt mới, dùng chung neo khi đổi biểu cảm.',TEXT,MUTED)
    im.convert('RGB').save(OUT/'khung-mat-tran.png',optimize=True)

def viewport_board(battle):
    im=board((1664,1035),'Mặt trong trận · kiểm ở cỡ chơi',
       'Ảnh sân đã chụp + ghép nguồn NV0 ở cùng H  •  Các ô 1× dùng đúng pixel màn hình')
    d=ImageDraw.Draw(im)
    root=ROOT/'screenshots/sd-12/cau-vong-duyet'
    columns=[(960,24,135),(640,1000,135)]
    specs={}
    for width,left,top in columns:
        screen=Image.open(root/f'02-cau-vong-mo-man-{width}.png').convert('RGBA')
        im.alpha_composite(screen,(left,top))
        d=ImageDraw.Draw(im)
        f=width/960
        screen_rect=PLAY[width]['screen_rect']
        d.rectangle(tuple((left if i%2==0 else top)+v for i,v in enumerate(screen_rect)),outline='#fff39e',width=1)
        yy=top+screen.height+12
        min_y=yy+68
        card(im,(left,yy,left+width,min_y+200))
        d=ImageDraw.Draw(im)
        txt(d,(left+16,yy+13),f'{width} × {screen.height}   ·   P1 ≈ {PLAY[width]["height"]} px',TAG)
        txt(d,(left+16,yy+42),'Quỳ chờ · Bò A · Nằm cầm    |    trên Nam, dưới Nữ',SMALL,MUTED)
        d.rounded_rectangle((left+19,min_y+3,left+415,min_y+161),radius=8,fill='#d6e6ed')
        specs[str(width)]={}
        for yindex,sex in enumerate(POSES):
            samples=[]
            for j,i in enumerate([0,1,3]):
                pose=POSES[sex][i]
                source=crop_pose(sex,i)
                H=pose['head'][1][1]-pose['head'][0][1]
                s=33*f/H
                transformed=source.resize(tuple(round(dim*s) for dim in source.size),Image.Resampling.LANCZOS)
                y=round(min_y+71+yindex*76-(pose['ground']-pose['crop'][1])*s)
                x=left+31+j*132
                im.alpha_composite(transformed,(x,y))
                samples.append(round2(pose['silhouette_h']*s))
            specs[str(width)][sex]=samples
        d=ImageDraw.Draw(im)
        txt(d,(left+28,min_y+171),'Mẫu NV0 · giữ đầu H33 / H22 (1×)',SMALL,MUTED)
        crop=screen.crop(PLAY[width]['crop'])
        c=w=3 if width==960 else 2
        x0=left+435
        if width==640:
            c=2
        crop=crop.resize((crop.width*c,crop.height*c),Image.Resampling.NEAREST)
        im.alpha_composite(crop,(x0,min_y))
        txt(ImageDraw.Draw(im),(x0,min_y+crop.height+10),f'Ảnh P1 phóng ×{c}',SMALL,MUTED)
    # The older round frame is registered against the locked side eye. This is an optics check, not outfit integration.
    left,top=1000,802
    card(im,(left,top,1640,1006),'Kính tròn hiện tại · phép thử 640 × 360')
    glasses=Image.open(ROOT/'art/equipment/body/chuan/glasses_round_side.png').convert('RGBA')
    for j,sex in enumerate(POSES):
        pose=POSES[sex][0]
        base=crop_src(Path('nv0')/POSES_FILE[sex])
        H=pose['head'][1][1]-pose['head'][0][1]
        s=H/732
        eye=pose['head'][2]
        g=glasses.resize((round(534*s),round(254*s)),Image.Resampling.LANCZOS)
        c0=(61,103,362,380) if sex=='nam' else (56,105,369,390)
        base=base.crop(c0)
        altered=base.copy()
        altered.alpha_composite(g,(round(eye[0]+(548-922)*s-c0[0]),round(eye[1]+(676-790)*s-c0[1])))
        x=left+25+j*302
        for idx,img in enumerate([base,altered]):
            real=img.resize(tuple(round(dim*22/H) for dim in img.size),Image.Resampling.LANCZOS)
            im.alpha_composite(real,(x+idx*51,top+53))
            blown=real.resize((real.width*3,real.height*3),Image.Resampling.NEAREST)
            im.alpha_composite(blown,(x+107+idx*100,top+44))
        txt(ImageDraw.Draw(im),(x,top+159),('Nam' if sex=='nam' else 'Nữ')+' · 1× bên trái, 3× bên phải',SMALL,MUTED)
    im.convert('RGB').save(OUT/'co-that-tran.png',optimize=True)
    return specs

def main():
    measure_concepts()
    avatar=avatar_data()
    battle=battle_data()
    for sex in POSES:
        avatar_board(sex,avatar['sexes'][sex])
        battle_board(sex,battle['concepts'][sex])
    avatar_face_board(avatar)
    side_face_board()
    zone_board(avatar)
    battle['visual_height_by_size']=viewport_board(battle)
    as_json(OUT/'skeleton-avatar.json',avatar)
    as_json(OUT/'skeleton-tran.json',battle)

if __name__=='__main__':
    main()

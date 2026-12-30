using namespace render;
using namespace std::filesystem;

const std::string PROCESS  = "RocketLeague.exe";
const std::string CFG_FILE = "odyssey_cfg.cfg";
uint64 ENG_GAMEPLAYERS = 0x760;
uint64 LP_ACTOR = 0x78;
uint64 PC_CAMERA = 0x480;
uint64 PCTA_CAR = 0xA38;
uint64 PCTA_VINPUT = 0xA48;
uint64 PCTA_FLAGS = 0xA6C;
uint64 PCTA_OVERRIDE = 0xBB0;
uint64 PCTA_ENGINESHARE = 0xC58;
uint64 CAM_POV = 0x43C;
uint64 RB_STATE = 0x5E0;
uint64 V_FLAGS = 0x818;
uint64 V_INPUT = 0x81C;
uint64 V_PRI = 0x858;
uint64 V_BOOST = 0x898;
uint64 V_DODGE = 0x8A0;
uint64 V_JUMP = 0x8B0;
uint64 V_DJUMP = 0x8B8;
uint64 V_REP_THROTTLE = 0x840;
uint64 CAR_GAMEEVENT = 0xAE8;
uint64 COMP_ACTIVE = 0x278;
uint64 COMP_REP_ACTIVE = 0x27D;
uint64 BOOST_CUR = 0x358;
uint64 BOOST_UNLIMITED = 0x37C;
uint64 BOOST_REP = 0x385;
uint64 PRI_TEAM = 0x2B0;
uint64 PRI_NAME = 0x288;
uint64 PRI_PING = 0x280;
uint64 PRI_EXACTPING = 0x2E4;
uint64 PRI_UNIQUEID = 0x2F8;
uint64 TEAM_INDEX = 0x280;
uint64 GE_PRIS = 0x340;
uint64 GE_CARS = 0x350;
uint64 GE_STATE_NAME = 0x388;
uint64 GE_BALLS = 0x9D0;
uint64 GE_TIME_LEFT = 0x95C;
uint64 BALL_RADIUS = 0x8A8;
uint64 ACT_LOC = 0x90;
uint64 ACT_WORLDINFO = 0x130;
uint64 PAD_DELAY = 0x26C;
uint64 PAD_REP = 0x2A0;
uint64 PAD_REP2 = 0x2B0;
uint64 PAD_AMOUNT = 0x308;
uint64 ES_PHYSFRAME = 0x1E8;
uint64 ES_REPFRAME = 0x1F0;
uint64 HM_CAM_CSA = 0x7D8;
uint64 CAM_LIMITS = 0x6F0;
uint64 CSA_PROFILE = 0x278;
uint64 HM_CSA_FLAGS = 0x2A4;
uint64 HM_GOALS = 0x47C;
uint64 HM_ASSISTS = 0x484;
uint64 HM_SAVES = 0x488;
uint64 PRI_DEMOS = 0x490;
uint64 PRI_TOUCHES = 0x7D4;
uint64 PRI_EPIC = 0x9E0;
uint64 PRI_AERIAL = 0x9EC;
uint64 PRI_BICYCLE = 0x9F0;
uint64 PRI_RESETS = 0xA08;
uint64 PRI_CROSSBAR = 0xA10;
uint64 PRI_FLAGS = 0x4A0;
uint64 PRI_CAMSET = 0x688;
uint64 PRI_DODGEDZ = 0x798;
uint64 PRI_STEERSENS = 0x79C;
uint64 PRI_AIRSENS = 0x7A0;
uint64 PRI_PARTY = 0x720;
uint64 WI_TIMEDIL = 0x548;
uint64 WI_FLAGS = 0x3E8;
uint64 WI_NETMODE = 0x5D8;
uint64 PAWN_GRAVSCALE = 0x518;
uint64 PGS_FLAGS = 0xF0;
uint64 CTRL_PRI = 0x288;
uint64 OGS_PLAYLISTS = 0xC0;
uint64 DS_TABLES = 0x70;
uint64 PCTA_SIZE = 0xF38;
std::vector<uint64> CL_OFF = {0x47c, 0x488, 0x490, 0x7d4, 0x9e0, 0x9ec, 0x9f0, 0xa08, 0xa10};

uint64 RVA_GNAMES   = 0x2476938;
uint64 RVA_GOBJECTS = 0x2476980;
uint64 RVA_GENGINE  = 0x24cb7d8;
std::vector<uint64> g_eng_cands;
const uint64 O_NAME = 0x48;  const uint64 O_CLASS = 0x50;

std::unordered_map<std::string, float64> g_set;
std::unordered_map<std::string, float64> g_lo;
std::unordered_map<std::string, float64> g_hi;
std::vector<std::string> g_keys;
std::unordered_map<std::string, float64> g_def;

void def(const std::string& k, float64 v) {
    if (!g_set.contains(k)) { g_keys.push_back(k); g_def[k] = v; }
    g_set[k] = v;
}
void defr(const std::string& k, float64 v, float64 lo, float64 hi) {
    def(k, v);
    g_lo[k] = lo;
    g_hi[k] = hi;
}
float64 gv(const std::string& k) { return g_set[k]; }
bool gb(const std::string& k) { return g_set[k] > 0.5; }
void sv(const std::string& k, float64 v) { g_set[k] = v; }
bool S(const std::string& k) { return g_set[k] > 0.5; }
bool g_tm_dev = false;
bool tm_live() { return g_tm_dev && S("tm_on"); }
void def_col(const std::string& k, float64 r, float64 g, float64 b, float64 a) {
    def(k + "_r", r * 255.0);
    def(k + "_g", g * 255.0);
    def(k + "_b", b * 255.0);
    def(k + "_a", a * 255.0);
}
color gcol(const std::string& k) {
    return color(static_cast<uint8>(gv(k + "_r")), static_cast<uint8>(gv(k + "_g")), static_cast<uint8>(gv(k + "_b")), static_cast<uint8>(gv(k + "_a")));
}

void init_settings() {
    def("win_x", -1.0); def("win_y", -1.0); def("tab", 0.0); def("k_menu", 45.0); def("k_panic", 35.0);
    def("pr_on", 0.0); def("pr_goalonly", 0.0); defr("pr_secs", 3.0, 0.5, 6.0); defr("pr_width", 2.0, 1.0, 5.0);
    def("pr_fade", 1.0); def("pr_bounces", 1.0); def("pr_land", 1.0); def("pr_goalwarn", 0.0);
    def("oc_on", 0.0); defr("oc_secs", 1.5, 0.5, 4.0); def("rot_on", 0.0); def("ko_on", 0.0); def("sl_on", 0.0); defr("sl_dist", 1500.0, 500.0, 4000.0);
    def_col("pr_col", 1.0, 1.0, 1.0, 0.9);
    def("ic_on", 0.0); def("ic_label", 1.0); defr("ic_size", 1.0, 0.5, 2.0);
    def_col("ic_col", 0.38, 0.84, 0.55, 1.0);
    def("bt_on", 0.0); def("bt_small", 1.0); def("bt_circle", 1.0); def("bt_text", 1.0); defr("bt_size", 1.0, 0.6, 2.0);
    defr("bt_z", 60.0, 0.0, 300.0); defr("bt_maxdist", 6000.0, 1000.0, 12000.0); def("bt_avail", 0.0);
    def_col("bt_col", 1.0, 0.75, 0.25, 1.0);
    def("eb_on", 0.0); def("sc_on", 0.0); def("sc_tab", 1.0); def("ei_on", 0.0); def("ei_team", 0.0); def("ei_flip", 1.0); def("eb_team", 0.0); def("eb_names", 1.0); def("eb_text", 1.0); defr("eb_w", 64.0, 30.0, 140.0); defr("eb_z", 130.0, 60.0, 300.0);
    def("hb_on", 0.0); def("hb_team", 0.0); def("hb_gate", 1.0); defr("hb_gate_d", 900.0, 300.0, 1200.0);
    def_col("hb_col", 1.0, 0.35, 0.35, 0.9);
    def("hud_on", 0.0); def("hud_ball", 1.0); def("hud_self", 1.0); def("hud_time", 1.0);
    def("ab_on", 0.0); def("ab_key", 70.0); def("ab_mode", 0.0); def("ab_goal", 1.0); def("ab_dodge", 1.0);
    def("ab_autoboost", 1.0); def("ab_drive", 1.0); def("ab_fast", 1.0); defr("ab_margin", 0.8, 0.5, 0.95); defr("ab_final", 0.22, 0.05, 0.6); defr("ab_turn", 1.0, 0.4, 2.0);
    defr("dr_soft", 280.0, 150.0, 600.0); def("dr_log", 0.0);
    defr("dr_pose_t", 0.55, 0.3, 1.2); defr("dr_firm", 450.0, 200.0, 900.0); defr("dr_brake", 750.0, 400.0, 1000.0); defr("dr_vmax", 1300.0, 600.0, 2000.0); defr("dr_turn", 0.45, 0.2, 0.8); defr("dr_need_t", 1.0, 0.6, 3.0); defr("dr_stall_vz", 50.0, -200.0, 400.0); defr("dr_stall_t", 0.8, 0.2, 1.5); defr("dr_carry_v", 1350.0, 800.0, 1800.0); def("dr_r1_plan", 1.0);
    defr("bz_kx", 4.0, 0.5, 15.0); defr("bz_ky", 0.05, 0.0, 0.2); defr("bz_kh", 1.0, 0.0, 3.0); defr("bz_vmax", 1400.0, 800.0, 2300.0);
    defr("bz_kr", 1.0, 0.0, 4.0); defr("bz_rmax", 0.3, 0.05, 1.0); defr("bz_inside", 10.0, 0.0, 40.0); defr("bz_aim_tol", 10.0, 3.0, 30.0); defr("bz_aim_max", 25.0, 5.0, 90.0);
    defr("bz_set", -15.0, -40.0, 40.0); defr("bz_set_flick", 30.0, -20.0, 60.0); defr("bz_drib_t", 0.6, 0.0, 3.0); defr("bz_shift_t", 0.4, 0.1, 1.5);
    defr("bz_jump", 0.2, 0.05, 0.2); defr("bz_jump_p", 0.0, -1.0, 1.0); defr("bz_tilt_t", 0.0, 0.0, 0.8); defr("bz_tilt_p", 0.0, -1.0, 1.0);
    defr("bz_roll_t0", 0.08, 0.0, 0.3); defr("bz_tilt", 0.3, 0.0, 1.0); defr("bz_thru", 1.0, 0.0, 1.0); defr("bz_stick", 45.0, 0.0, 90.0); defr("bz_reach", 240.0, 150.0, 350.0); def("bz_style", 0.0); defr("bz_tor_t", 0.90, 0.6, 1.1); defr("bz_tor_yaw", 0.55, 0.0, 1.0); defr("bz_tor_drag", -0.8, -1.0, 0.5); defr("bz_tor_stick", 60.0, 0.0, 90.0); defr("bz_tor_reach", 340.0, 200.0, 450.0); defr("bz_top_tilt", 45.0, 20.0, 80.0); defr("bz_top_sweep", 200.0, 90.0, 260.0); defr("bz_top_flick", 155.0, 90.0, 180.0); defr("bz_top_tmax", 1.08, 0.8, 1.4); defr("bz_top_minsweep", 150.0, 60.0, 250.0); defr("bz_top_elo", -35.0, -80.0, 30.0); defr("bz_top_ehi", 15.0, -40.0, 60.0); defr("bz_top_reach", 280.0, 150.0, 400.0); defr("bz_top_abort", 450.0, 250.0, 700.0); defr("bz_seat_dz", 1.5, 0.3, 6.0); defr("bz_seat_vz", 40.0, 5.0, 150.0); defr("bz_seat_wait", 0.5, 0.0, 1.5); defr("bz_spin_t", 0.35, 0.0, 0.6); defr("bz_spin_r", 0.6, 0.0, 1.0); defr("bz_nose_t", 0.7, 0.3, 0.9);
    defr("bz_flip_t", 0.30, 0.25, 1.1); def("bz_dodge_ball", 0.0); def("bz_side", 0.0); defr("bz_dodge_roll", 145.0, 60.0, 175.0); defr("bz_dodge_d", 205.0, 140.0, 300.0); defr("nn_double_boost", 45.0, 0.0, 100.0); defr("rs_reach", 3.0, -10.0, 30.0); defr("dr_flick_pct", 0.0, 0.0, 100.0); defr("dr_stall_close", 300.0, 150.0, 700.0); defr("dr_stall_err", 120.0, 40.0, 400.0); def("nn_double_brain", 0.0); defr("dr_flick_wait", 2.0, 0.0, 20.0); defr("dr_soft_rel", 650.0, 150.0, 1200.0); defr("dr_soft_t", 1.1, 0.6, 3.5); defr("dr_catch_k", 1.5, 0.5, 5.0); defr("dr_takeoff_t", 2.6, 1.0, 4.0);
    defr("dr_flip_dv", 250.0, 0.0, 800.0); defr("dr_flip_spin", 1.5, 0.3, 5.5); defr("dr_flip_wait", 1.2, 0.3, 3.0);
    def("st_on", 0.0); def("st_key", 71.0); def("st_dodge", 1.0);
    def("ad_on", 0.0); def("ad_key", 66.0);
    def("dm_on", 0.0); def("dd_on", 0.0); defr("dd_lead", 0.30, 0.15, 0.50); def("dm_key", 162.0); def("dm_team", 0.0);
    def("sf_on", 0.0); def("sf_key", 88.0); def("sf_right", 0.0); defr("sf_speed", 650.0, 200.0, 1400.0); defr("sf_yaw", 0.25, 0.0, 1.0); defr("sf_roll", 0.6, 0.0, 1.0); def("sf_rsign", 1.0); defr("sf_diag", 1.0, 0.1, 1.0); def("sf_cdr", 0.0);
    def("hf_on", 0.0); def("hf_key", 67.0); def("hf_left", 0.0);
    def("rc_on", 0.0); def("rc_always", 0.0); def("rc_key", 18.0); defr("rc_gain", 1.0, 0.3, 2.5);
    def("wd_on", 0.0); def("wd_key", 5.0); defr("wd_lead", 45.0, 10.0, 120.0);
    def("bt_marker", 1.0);
    def_col("ui_acc", 251.0 / 255.0, 142.0 / 255.0, 142.0 / 255.0, 1.0); def("ui_rainbow", 0.0); def("mmr_on", 0.0); def("mx_dev", 0.0); def("mx_veg", 0.0); def("mx_pig", 0.0); def("mx_skip", 0.0); def("cl_on", 0.0); def("cl_all", 0.0); def("cl_saves", 0.0); def("cl_demos", 0.0); def("cl_post", 0.0); def("hm_on", 0.0); def("hm_cam", 1.0); def("hm_cam_key", 32.0); def("hm_chat", 1.0); def("hm_chat_pct", 35.0); def("hm_gg", 1.0); def("duo_on", 0.0); def("duo_celebrate", 1.0); def("stage_on", 1.0); def("live_on", 0.0); def("df_on", 0.0); def("df_region", 0.0); def("df_pl", 1.0); def("df_name", 1.0); def("df_toast", 1.0); def("df_panel", 0.0); def("mx_skipkey", 32.0); def("df_tab", 0.0); def("mc_on", 0.0); def("fp_speed", 0.0); defr("fp_speed_v", 0.4, 0.05, 3.0); def("fp_speed_key", 0.0); def("fp_bgrav", 0.0); defr("fp_bgrav_v", 0.3, -2.0, 5.0); def("fp_cgrav", 0.0); defr("fp_cgrav_v", 0.5, -2.0, 5.0); def("fp_freeze", 0.0); def("fp_freeze_key", 70.0); defr("mc_fov", 125.0, 30.0, 170.0); defr("mc_dist", 320.0, 50.0, 3000.0); defr("mc_height", 110.0, 0.0, 2000.0); defr("mc_angle", -4.0, -89.0, 89.0); def("mmr_tab", 0.0); def("mmr_cars", 0.0); def("ui_scale", 1.0); def("wm_on", 1.0); def("kb_on", 1.0); def("kb_x", 0.8); def("kb_y", 6.0); def("bs_on", 1.0); def("bs_diag", 0.0);
    def("nn_on", 0.0); def("nn_key", 86.0); def("nn_toggle", 0.0); def("nn_brain", -1.0); def("nn_mirror", 0.0); def("nn_ghost", 1.0); def("nn_hud", 1.0); def("nn_hold", 0.0); def("nn_mavg", 1.0); def("nn_mix", 1.0); def("nn_aircalm", 1.0); defr("nn_aircalm_m", 0.6, 0.0, 3.0); def("nn_sfko", 1.0); def("nn_tiebreak", 1.0); def("nn_steady", 0.0); def("nn_cele", 1.0); def("ko_pad", 0.0); def("ko_5050", 1.0); defr("ko_5050_t", 0.14, 0.08, 0.35); def("nn_double", 0.0); def("nn_breezi", 0.0); def("tm_on", 0.0); defr("tm_port", 47321.0, 1024.0, 65535.0); defr("nn_bz_pct", 30.0, 0.0, 100.0); defr("nn_bz_time", 1.6, 0.5, 4.0); defr("nn_bz_settle", 0.35, 0.1, 2.0); defr("nn_double_pct", 40.0, 0.0, 100.0); defr("nn_smooth", 0.0, 0.0, 10.0); defr("nn_hold_land", 0.3, 0.2, 1.2); defr("nn_hold_ball", 0.3, 0.1, 1.0); defr("nn_hold_near", 120.0, 50.0, 400.0);
    def("sg_pitch", -1.0); def("sg_yaw", 1.0); def("sg_roll", -1.0);
    def("dbg", 0.0);
}

std::string g_cfg_msg = "";
void cfg_save() {
    std::string out = "";
    for (int64 i = 0; i < g_keys.size(); i++) {
        std::string k = g_keys[i];
        if (k == "tab") continue;
        out += k + "=" + std::format("{}", gv(k)) + "\n";
    }
    if (file_write(CFG_FILE, out)) g_cfg_msg = "saved " + CFG_FILE;
    else g_cfg_msg = "save failed";
}
bool cfg_load() {
    if (!exists(CFG_FILE)) { g_cfg_msg = "no " + CFG_FILE + " yet"; return false; }
    std::string s = file_read(CFG_FILE);
    int64 pos = 0;
    int64 len = s.size();
    while (pos < len) {
        int64 e = s.find("\n", pos);
        if (e < 0) e = len;
        std::string line = s.substr(pos, e - pos);
        pos = e + 1;
        int64 eq = line.find("=");
        if (eq <= 0) continue;
        std::string k = line.substr(0, eq);
        if (!g_set.contains(k) || k == "tab") continue;
        float64 v = std::stod(line.substr(eq + 1));
        if (g_lo.contains(k)) v = clamp(v, g_lo[k], g_hi[k]);
        g_set[k] = v;
    }
    if (abs(gv("ui_acc_r") - 147.9) < 1.0 && abs(gv("ui_acc_g") - 119.85) < 1.0 && gv("ui_acc_b") > 254.0) {
        sv("ui_acc_r", 251.0); sv("ui_acc_g", 142.0); sv("ui_acc_b", 142.0);
    }
    g_cfg_msg = "loaded " + CFG_FILE;
    return true;
}

proc_t g_g;
bool g_attached = false;
uint64 g_base = 0;
int64 g_pid = 0;
std::string g_attach_msg = "waiting for Rocket League";

uint64 g_pc = 0;
uint64 g_car = 0;
uint64 g_cam = 0;
uint64 g_ge = 0;
uint64 g_ge_pads = 0;
float64 SW = 1920.0;
float64 SH = 1080.0;
std::string dbg_err = "";

int64 phys_frame() {
    if (!valid_ptr(g_pc)) return -1;
    uint64 es = g_g.ru64(g_pc + PCTA_ENGINESHARE);
    if (!valid_ptr(es)) return -1;
    return static_cast<int64>(g_g.r32(es + ES_PHYSFRAME));
}
int64 rep_frame() {
    if (!valid_ptr(g_pc)) return -1;
    uint64 es = g_g.ru64(g_pc + PCTA_ENGINESHARE);
    if (!valid_ptr(es)) return -1;
    return static_cast<int64>(g_g.r32(es + ES_REPFRAME));
}
float64 ping_ms() {
    if (!valid_ptr(g_car)) return -1.0;
    uint64 pri = g_g.ru64(g_car + V_PRI);
    if (!valid_ptr(pri)) return -1.0;
    float64 ex = static_cast<float64>(g_g.rf32(pri + PRI_EXACTPING));
    if (is_finite(ex) && ex > 0.0) return ex < 2.0 ? ex * 1000.0 : ex;
    float64 b = static_cast<float64>(g_g.ru8(pri + PRI_PING)) * 4.0;
    return b > 0.0 ? b : -1.0;
}

[[packed]] struct RBS {
    float32 qx; float32 qy; float32 qz; float32 qw;
    float32 px; float32 py; float32 pz;
    float32 vx; float32 vy; float32 vz;
    float32 wx; float32 wy; float32 wz;
    float32 t;
};

bool valid_ptr(uint64 p) { return p > 0x10000 && p < 0x7FFFFFFFFFFF; }
uint64 g_img_size = 0;
int64 g_w_blocked = 0;
bool safe_w(uint64 a) {
    if (!valid_ptr(a)) { g_w_blocked++; return false; }
    uint64 sz = g_img_size > 0 ? g_img_size : 0x8000000;
    if (g_base == 0 || (a + 8 > g_base && a < g_base + sz)) { g_w_blocked++; return false; }
    return true;
}
void wsf32(uint64 a, float32 v) { if (safe_w(a)) g_g.wf32(a, v); }
void wsu32(uint64 a, uint32 v) { if (safe_w(a)) g_g.wu32(a, v); }
int64 now_ms() { return perf_time() * 1000 / perf_frequency(); }

struct CarS {
    uint64 a;
    bool local; int64 team; bool ground; bool sonic;
    float64 px; float64 py; float64 pz;
    float64 vx; float64 vy; float64 vz;
    float64 qx; float64 qy; float64 qz; float64 qw;
    float64 boost;
    std::string name;
    std::string key;
};
std::vector<CarS> g_cars;
bool g_ball_ok = false;
float64 g_bx = 0.0; float64 g_by = 0.0; float64 g_bz = 0.0;
float64 g_bvx = 0.0; float64 g_bvy = 0.0; float64 g_bvz = 0.0;
float64 g_bwx = 0.0; float64 g_bwy = 0.0; float64 g_bwz = 0.0;
float64 g_time_left = 0.0;
int64 g_local_team = 0;
int64 g_local_idx = -1;

std::string read_fstring(uint64 a) {
    uint64 d = g_g.ru64(a);
    int32 n = g_g.r32(a + 8);
    if (!valid_ptr(d) || n <= 0 || n > 64) return "";
    std::wstring w = g_g.rws(d, n);
    std::string s = "";
    for (int64 k = 0; k < w.size(); k++) {
        int64 ch = static_cast<int64>(w[k]);
        if (ch == 0) break;
        s += (ch >= 32 && ch < 127) ? chr(ch) : "?";
    }
    return s;
}

int64 car_team(uint64 car) {
    uint64 pri = g_g.ru64(car + V_PRI);
    if (!valid_ptr(pri)) return -1;
    uint64 team = g_g.ru64(pri + PRI_TEAM);
    if (!valid_ptr(team)) return -1;
    return g_g.r32(team + TEAM_INDEX);
}

std::string uid_key(uint64 a) {
    uint64 u = g_g.ru64(a);
    if (u != 0) return std::format("u{:x}", u);
    std::string e = read_fstring(a + 0x30);
    return e.size() > 0 ? "e" + e : "";
}

void read_state() {
    g_cars.clear();
    g_ball_ok = false;
    g_local_idx = -1;
    if (!g_attached || !valid_ptr(g_ge)) return;
    uint64 ca = g_g.ru64(g_ge + GE_CARS);
    int32 cn = g_g.r32(g_ge + GE_CARS + 8);
    if (cn < 0 || cn > 16) cn = 0;
    for (int64 i = 0; i < cn; i++) {
        uint64 c = g_g.ru64(ca + static_cast<uint64>(i) * 8);
        if (!valid_ptr(c)) continue;
        RBS r = g_g.__rvm<RBS>(c + RB_STATE);
        CarS s;
        s.a = c;
        s.local = c == g_car;
        s.team = car_team(c);
        uint32 fl = g_g.ru32(c + V_FLAGS);
        s.ground = (fl & 0x10u) != 0;
        s.sonic = (fl & 0x20u) != 0;
        s.px = r.px; s.py = r.py; s.pz = r.pz;
        s.vx = r.vx; s.vy = r.vy; s.vz = r.vz;
        s.qx = r.qx; s.qy = r.qy; s.qz = r.qz; s.qw = r.qw;
        uint64 bc = g_g.ru64(c + V_BOOST);
        s.boost = -1.0;
        if (valid_ptr(bc)) {
            if (s.local) s.boost = static_cast<float64>(g_g.rf32(bc + BOOST_CUR)) * 100.0;
            else s.boost = static_cast<float64>(g_g.ru8(bc + BOOST_REP)) / 255.0 * 100.0;
        }
        uint64 pri = g_g.ru64(c + V_PRI);
        s.name = valid_ptr(pri) ? read_fstring(pri + PRI_NAME) : "";
        s.key = (valid_ptr(pri) && (S("mmr_on") || S("duo_on"))) ? uid_key(pri + PRI_UNIQUEID) : "";
        if (s.local) { g_local_team = s.team; g_local_idx = g_cars.size(); }
        g_cars.push_back(s);
    }
    uint64 ba = g_g.ru64(g_ge + GE_BALLS);
    int32 bn = g_g.r32(g_ge + GE_BALLS + 8);
    if (bn > 0 && bn < 8) {
        uint64 b = g_g.ru64(ba);
        if (valid_ptr(b)) {
            RBS r = g_g.__rvm<RBS>(b + RB_STATE);
            g_bx = r.px; g_by = r.py; g_bz = r.pz;
            g_bvx = r.vx; g_bvy = r.vy; g_bvz = r.vz;
            g_bwx = r.wx; g_bwy = r.wy; g_bwz = r.wz;
            g_ball_ok = is_finite(g_bx) && abs(g_bx) < 20000.0;
        }
    }
    g_time_left = g_g.rf32(g_ge + GE_TIME_LEFT);
}

float64 cam_x = 0.0; float64 cam_y = 0.0; float64 cam_z = 0.0;
float64 cfx = 1.0; float64 cfy = 0.0; float64 cfz = 0.0;
float64 crx = 0.0; float64 cry = 1.0; float64 crz = 0.0;
float64 cux = 0.0; float64 cuy = 0.0; float64 cuz = 1.0;
float64 cam_f = 1000.0;
bool cam_ok = false;

void read_camera() {
    cam_ok = false;
    if (!valid_ptr(g_cam)) return;
    uint64 a = g_cam + CAM_POV;
    cam_x = g_g.rf32(a); cam_y = g_g.rf32(a + 4); cam_z = g_g.rf32(a + 8);
    float64 k = 6.283185307179586 / 65536.0;
    float64 p = static_cast<float64>(g_g.r32(a + 12)) * k;
    float64 y = static_cast<float64>(g_g.r32(a + 16)) * k;
    float64 r = static_cast<float64>(g_g.r32(a + 20)) * k;
    float64 fov = g_g.rf32(a + 24);
    if (fov < 10.0 || fov > 170.0) return;
    float64 SP = sin(p); float64 CP = cos(p); float64 SY = sin(y); float64 CY = cos(y); float64 SR = sin(r); float64 CR = cos(r);
    cfx = CP * CY; cfy = CP * SY; cfz = SP;
    crx = SR * SP * CY - CR * SY; cry = SR * SP * SY + CR * CY; crz = -SR * CP;
    cux = -(CR * SP * CY + SR * SY); cuy = CY * SR - CR * SP * SY; cuz = CR * CP;
    cam_f = (SW * 0.5) / tan(fov * 0.5 * 3.141592653589793 / 180.0);
    cam_ok = true;
}

bool proj(float64 x, float64 y, float64 z, float64& sx, float64& sy) {
    if (!cam_ok) return false;
    float64 dx = x - cam_x; float64 dy = y - cam_y; float64 dz = z - cam_z;
    float64 fz = dx * cfx + dy * cfy + dz * cfz;
    if (fz < 1.0) return false;
    float64 rx = dx * crx + dy * cry + dz * crz;
    float64 uy = dx * cux + dy * cuy + dz * cuz;
    sx = SW * 0.5 + rx / fz * cam_f;
    sy = SH * 0.5 - uy / fz * cam_f;
    return sx > -2000.0 && sx < SW + 2000.0 && sy > -2000.0 && sy < SH + 2000.0;
}

const float64 AR_X = 4096.0;
const float64 AR_Y = 5120.0;
const float64 AR_Z = 2044.0;
const float64 AR_CORNER = 8064.0;
const float64 AR_FILLET = 256.0;
const float64 GOAL_X = 892.755;
const float64 GOAL_Z = 642.775;
const float64 GOAL_DEPTH = 880.0;

float64 round_min(float64 a, float64 b, float64 r) {
    if (a < r && b < r) {
        float64 dx = r - a; float64 dy = r - b;
        return r - sqrt(dx * dx + dy * dy);
    }
    return min(a, b);
}
float64 arena_d(float64 x, float64 y, float64 z) {
    float64 ax = abs(x); float64 ay = abs(y);
    float64 dside = AR_X - ax;
    float64 dback = AR_Y - ay;
    float64 dcorn = (AR_CORNER - ax - ay) * 0.7071067811865476;
    float64 dh = min(dside, min(dback, dcorn));
    float64 df = round_min(z, dh, AR_FILLET);
    float64 dc = round_min(AR_Z - z, dh, AR_FILLET);
    float64 d = min(df, dc);
    float64 dg = min(min(GOAL_X - ax, GOAL_Z - z), min(z, AR_Y + GOAL_DEPTH - ay));
    if (ay > AR_Y - 400.0) d = max(d, dg);
    return d;
}
void arena_n(float64 x, float64 y, float64 z, float64& nx, float64& ny, float64& nz) {
    float64 e = 1.0;
    nx = arena_d(x + e, y, z) - arena_d(x - e, y, z);
    ny = arena_d(x, y + e, z) - arena_d(x, y - e, z);
    nz = arena_d(x, y, z + e) - arena_d(x, y, z - e);
    float64 l = sqrt(nx * nx + ny * ny + nz * nz);
    if (l < 1e-9) { nx = 0.0; ny = 0.0; nz = 1.0; return; }
    nx = nx / l; ny = ny / l; nz = nz / l;
}

const float64 BALL_R = 93.15;
const float64 GRAV = -650.0;
const float64 BALL_DRAG = 0.03;
const float64 BALL_MAXV = 6000.0;
const float64 BALL_MAXW = 6.0;
const float64 B_REST = 0.6;
const float64 B_MU = 0.285;
const float64 B_A = 0.0003;
const float64 B_Y = 2.0;
const float64 SIM_DT = 1.0 / 120.0;

std::vector<float64> g_px; std::vector<float64> g_py; std::vector<float64> g_pz;
std::vector<int64> g_pbounce;
int64 g_goal_step = -1;
int64 g_goal_side = 0;
int64 g_land_step = -1;

int64 sim_core(float64 x, float64 y, float64 z, float64 vx, float64 vy, float64 vz, float64 wx, float64 wy, float64 wz, float64 secs,
               std::vector<float64>& ox, std::vector<float64>& oy, std::vector<float64>& oz, std::vector<int64>& ob, int64& land, int64& gside) {
    ox.clear(); oy.clear(); oz.clear(); ob.clear();
    land = -1; gside = 0;
    int64 steps = static_cast<int64>(secs / SIM_DT);
    float64 damp = pow(1.0 - BALL_DRAG, SIM_DT);
    int64 cool = 0;
    for (int64 i = 0; i < steps; i++) {
        vz = vz + GRAV * SIM_DT;
        vx = vx * damp; vy = vy * damp; vz = vz * damp;
        float64 sp = sqrt(vx * vx + vy * vy + vz * vz);
        if (sp > BALL_MAXV) { float64 k = BALL_MAXV / sp; vx = vx * k; vy = vy * k; vz = vz * k; }
        x = x + vx * SIM_DT; y = y + vy * SIM_DT; z = z + vz * SIM_DT;
        float64 d = arena_d(x, y, z);
        if (d < BALL_R) {
            float64 nx = 0.0; float64 ny = 0.0; float64 nz = 0.0;
            arena_n(x, y, z, nx, ny, nz);
            float64 vn = vx * nx + vy * ny + vz * nz;
            if (vn < 0.0) {
                float64 pvx = vn * nx; float64 pvy = vn * ny; float64 pvz = vn * nz;
                float64 qx = vx - pvx; float64 qy = vy - pvy; float64 qz = vz - pvz;
                float64 sx = BALL_R * (ny * wz - nz * wy) + qx;
                float64 sy = BALL_R * (nz * wx - nx * wz) + qy;
                float64 sz = BALL_R * (nx * wy - ny * wx) + qz;
                float64 sl = max(sqrt(sx * sx + sy * sy + sz * sz), 0.0001);
                float64 ratio = abs(vn) / sl;
                float64 fk = min(1.0, B_Y * ratio) * B_MU;
                float64 dpx = -fk * sx; float64 dpy = -fk * sy; float64 dpz = -fk * sz;
                wx = wx + B_A * BALL_R * (dpy * nz - dpz * ny);
                wy = wy + B_A * BALL_R * (dpz * nx - dpx * nz);
                wz = wz + B_A * BALL_R * (dpx * ny - dpy * nx);
                vx = vx - (1.0 + B_REST) * pvx + dpx;
                vy = vy - (1.0 + B_REST) * pvy + dpy;
                vz = vz - (1.0 + B_REST) * pvz + dpz;
                if (cool <= 0 && abs(vn) > 120.0) { ob.push_back(i); cool = 6; }
                if (land < 0 && nz > 0.85 && z < 300.0) land = i;
            }
            x = x + nx * (BALL_R - d); y = y + ny * (BALL_R - d); z = z + nz * (BALL_R - d);
        }
        cool--;
        float64 wl = sqrt(wx * wx + wy * wy + wz * wz);
        if (wl > BALL_MAXW) { float64 k = BALL_MAXW / wl; wx = wx * k; wy = wy * k; wz = wz * k; }
        ox.push_back(x); oy.push_back(y); oz.push_back(z);
        if (abs(y) > AR_Y + BALL_R && abs(x) < GOAL_X && z < GOAL_Z) {
            gside = y > 0.0 ? 1 : -1;
            return i;
        }
    }
    return -1;
}

void simulate(float64 secs) {
    if (!g_ball_ok) {
        g_px.clear(); g_py.clear(); g_pz.clear(); g_pbounce.clear();
        g_goal_step = -1; g_land_step = -1; g_goal_side = 0;
        return;
    }
    g_goal_step = sim_core(g_bx, g_by, g_bz, g_bvx, g_bvy, g_bvz, g_bwx, g_bwy, g_bwz, secs, g_px, g_py, g_pz, g_pbounce, g_land_step, g_goal_side);
}

std::vector<int64> g_chk_t; std::vector<float64> g_chk_x; std::vector<float64> g_chk_y; std::vector<float64> g_chk_z;
float64 g_pred_err = -1.0;
int64 g_chk_last = 0;
void pred_check(int64 now) {
    while (g_chk_t.size() > 0 && g_chk_t[0] <= now) {
        if (g_ball_ok && now - g_chk_t[0] < 60) {
            float64 dx = g_bx - g_chk_x[0]; float64 dy = g_by - g_chk_y[0]; float64 dz = g_bz - g_chk_z[0];
            float64 e = sqrt(dx * dx + dy * dy + dz * dz);
            if (e < 3000.0) g_pred_err = g_pred_err < 0.0 ? e : g_pred_err * 0.9 + e * 0.1;
        }
        g_chk_t.erase(g_chk_t.begin()); g_chk_x.erase(g_chk_x.begin()); g_chk_y.erase(g_chk_y.begin()); g_chk_z.erase(g_chk_z.begin());
    }
    int64 k = 119;
    if (now - g_chk_last >= 100 && g_px.size() > k && (g_goal_step < 0 || g_goal_step > k)) {
        g_chk_last = now;
        g_chk_t.push_back(now + 1000); g_chk_x.push_back(g_px[k]); g_chk_y.push_back(g_py[k]); g_chk_z.push_back(g_pz[k]);
    }
}

std::vector<float64> g_reach;
void build_reach(float64 v0, float64 boost) {
    g_reach.clear();
    float64 v = max(0.0, v0);
    float64 d = 0.0;
    float64 b = boost;
    for (int64 i = 0; i < g_px.size(); i++) {
        float64 a = 0.0;
        if (v < 1400.0) a = 1600.0 - v * (1440.0 / 1400.0);
        else if (v < 1410.0) a = 160.0 * (1410.0 - v) / 10.0;
        if (b > 0.0) { a = a + 991.667; b = b - 33.3 * SIM_DT; }
        v = min(2300.0, v + a * SIM_DT);
        d = d + v * SIM_DT;
        g_reach.push_back(d);
    }
}
int64 g_ic_step = -1;
bool g_ic_air = false;
void find_intercept() {
    g_ic_step = -1;
    if (g_local_idx < 0 || g_px.size() == 0) return;
    CarS c = g_cars[g_local_idx];
    float64 fx = 1.0 - 2.0 * (c.qy * c.qy + c.qz * c.qz);
    float64 fy = 2.0 * (c.qx * c.qy + c.qw * c.qz);
    float64 vf = c.vx * fx + c.vy * fy;
    build_reach(vf, max(0.0, c.boost));
    for (int64 i = 0; i < g_px.size(); i++) {
        float64 t = static_cast<float64>(i + 1) * SIM_DT;
        float64 dx = g_px[i] - c.px; float64 dy = g_py[i] - c.py;
        float64 dist = sqrt(dx * dx + dy * dy) - 110.0;
        float64 h = g_pz[i];
        if (h < 260.0) {
            if (g_reach[i] >= dist) { g_ic_step = i; g_ic_air = false; return; }
        } else {
            float64 an = 408.0;
            float64 tz = (-292.0 + sqrt(292.0 * 292.0 + 2.0 * an * max(0.0, h - 60.0))) / an;
            if (t < tz || c.boost < tz * 33.3) continue;
            if (g_reach[i] * 0.85 >= dist) { g_ic_step = i; g_ic_air = true; return; }
        }
    }
}

struct CarEta { int64 step; bool air; };
std::vector<CarEta> g_eta;

int64 eta_step(CarS& c, bool& air) {
    air = false;
    if (g_px.size() == 0) return -1;
    float64 fx = 1.0 - 2.0 * (c.qy * c.qy + c.qz * c.qz);
    float64 fy = 2.0 * (c.qx * c.qy + c.qw * c.qz);
    float64 fl = sqrt(fx * fx + fy * fy);
    if (fl > 1e-6) { fx = fx / fl; fy = fy / fl; }
    float64 v = max(0.0, c.vx * fx + c.vy * fy);
    float64 b = max(0.0, c.boost);
    float64 tdx = g_px[0] - c.px; float64 tdy = g_py[0] - c.py;
    float64 tl = sqrt(tdx * tdx + tdy * tdy);
    float64 ang = tl > 1.0 ? acos(clamp((tdx * fx + tdy * fy) / tl, -1.0, 1.0)) : 0.0;
    int64 turn = static_cast<int64>(ang / 3.14159265 * 0.7 / SIM_DT);
    float64 d = 0.0;
    for (int64 i = 0; i < g_px.size(); i++) {
        if (i >= turn) {
            float64 a = 0.0;
            if (v < 1400.0) a = 1600.0 - v * (1440.0 / 1400.0);
            else if (v < 1410.0) a = 160.0 * (1410.0 - v) / 10.0;
            if (b > 0.0) { a = a + 991.667; b = b - 33.3 * SIM_DT; }
            v = min(2300.0, v + a * SIM_DT);
            d = d + v * SIM_DT;
        }
        float64 t = static_cast<float64>(i + 1) * SIM_DT;
        float64 dx = g_px[i] - c.px; float64 dy = g_py[i] - c.py;
        float64 dist = sqrt(dx * dx + dy * dy) - 110.0;
        float64 h = g_pz[i];
        if (h < 260.0) {
            if (d >= dist) return i;
        } else {
            float64 an = 408.0;
            float64 tz = (-292.0 + sqrt(292.0 * 292.0 + 2.0 * an * max(0.0, h - 60.0))) / an;
            if (t >= tz && c.boost >= tz * 33.3 && d * 0.85 >= dist) { air = true; return i; }
        }
    }
    return -1;
}

void compute_etas() {
    g_eta.clear();
    for (int64 i = 0; i < g_cars.size(); i++) {
        CarEta e; e.air = false;
        CarS c = g_cars[i];
        e.step = eta_step(c, e.air);
        g_eta.push_back(e);
    }
}
float64 eta_s(int64 i) { if (i < 0 || i >= g_eta.size() || g_eta[i].step < 0) return 1e9; return static_cast<float64>(g_eta[i].step + 1) * SIM_DT; }

struct Pad {
    uint64 a; uint64 b;
    float64 x; float64 y; float64 z;
    bool big; float64 delay;
    bool picked; int64 t_pick; bool known;
    uint32 sig;
};
std::vector<Pad> g_pads;
mutex g_pad_m;
std::unordered_map<uint64, std::string> g_cls_name;

std::string name_of(uint64 gn, int32 idx) {
    std::wstring w = g_g.rws(g_g.ru64(gn + static_cast<uint64>(idx) * 8) + 0x18, 64);
    std::string s = "";
    for (int64 k = 0; k < w.size(); k++) s += chr(static_cast<int64>(w[k]) & 0x7F);
    return s;
}
uint64 g_pc_ok = 0;
bool is_pc_obj(uint64 pc) {
    if (!safe_w(pc)) return false;
    if (pc == g_pc_ok) return true;
    uint64 cls = g_g.ru64(pc + O_CLASS);
    if (!valid_ptr(cls)) return false;
    uint64 gn = g_g.ru64(g_base + RVA_GNAMES);
    if (!valid_ptr(gn)) return false;
    std::string nm = name_of(gn, g_g.r32(cls + O_NAME));
    if (nm.find("PlayerController") < 0) return false;
    g_pc_ok = pc;
    return true;
}
std::string g_off_msg = "";
uint64 g_off_base = 0;
std::unordered_map<std::string, bool> g_want;
std::unordered_map<std::string, bool> g_want_prop;
std::unordered_map<std::string, uint64> g_off;
std::unordered_map<std::string, uint32> g_msk;
void want_off(const std::string& c, const std::string& p) { g_want[c + "." + p] = true; g_want_prop[p] = true; }
uint64 off_of(const std::string& nm, const std::string& key, uint64 cur, uint64 add, uint32 mask, std::string& missing) {
    if (!g_off.contains(key) || (mask != 0 && g_msk[key] != mask)) { missing += " " + nm; return cur; }
    uint64 v = g_off[key] + add;
    if (v != cur) println(std::format("[odyssey] {} moved 0x{:x} -> 0x{:x}", nm, cur, v));
    return v;
}
bool resolve_offsets(uint64 b) {
    g_want.clear(); g_want_prop.clear(); g_off.clear(); g_msk.clear();
    want_off("Engine", "GamePlayers");
    want_off("Player", "Actor");
    want_off("PlayerController", "PlayerCamera");
    want_off("PlayerController_TA", "Car");
    want_off("PlayerController_TA", "VehicleInput");
    want_off("PlayerController_TA", "bOverrideInput");
    want_off("PlayerController_TA", "OverrideInput");
    want_off("PlayerController_TA", "EngineShare");
    want_off("Camera", "CameraCache");
    want_off("RBActor_TA", "RBState");
    want_off("Vehicle_TA", "bOnGround");
    want_off("Vehicle_TA", "Input");
    want_off("Vehicle_TA", "PRI");
    want_off("Vehicle_TA", "BoostComponent");
    want_off("Vehicle_TA", "DodgeComponent");
    want_off("Vehicle_TA", "JumpComponent");
    want_off("Vehicle_TA", "DoubleJumpComponent");
    want_off("Vehicle_TA", "ReplicatedThrottle");
    want_off("Car_TA", "GameEvent");
    want_off("CarComponent_TA", "bActive");
    want_off("CarComponent_TA", "ReplicatedActive");
    want_off("CarComponent_Boost_TA", "CurrentBoostAmount");
    want_off("CarComponent_Boost_TA", "UnlimitedBoostRefCount");
    want_off("CarComponent_Boost_TA", "ReplicatedBoost");
    want_off("PlayerReplicationInfo", "Team");
    want_off("PlayerReplicationInfo", "PlayerName");
    want_off("PlayerReplicationInfo", "Ping");
    want_off("PlayerReplicationInfo", "ExactPing");
    want_off("PlayerReplicationInfo", "UniqueId");
    want_off("TeamInfo", "TeamIndex");
    want_off("GameEvent_TA", "PRIs");
    want_off("GameEvent_TA", "Cars");
    want_off("GameEvent_TA", "ReplicatedStateName");
    want_off("GameEvent_Soccar_TA", "GameBalls");
    want_off("GameEvent_Soccar_TA", "GameTimeRemaining");
    want_off("Ball_TA", "Radius");
    want_off("Actor", "Location");
    want_off("Actor", "WorldInfo");
    want_off("VehiclePickup_TA", "RespawnDelay");
    want_off("VehiclePickup_TA", "ReplicatedPickupData");
    want_off("VehiclePickup_TA", "NewReplicatedPickupData");
    want_off("VehiclePickup_Boost_TA", "BoostAmount");
    want_off("EngineShare_TA", "PhysicsFrame");
    want_off("EngineShare_TA", "ReplicatedPhysicsFrame");
    want_off("Camera_TA", "CameraSettings");
    want_off("Camera_TA", "FOVLimits");
    want_off("CameraSettingsActor_TA", "ProfileSettings");
    want_off("CameraSettingsActor_TA", "bUsingSecondaryCamera");
    want_off("PRI_TA", "MatchGoals");
    want_off("PRI_TA", "MatchAssists");
    want_off("PRI_TA", "MatchSaves");
    want_off("PRI_TA", "MatchDemolishes");
    want_off("PRI_TA", "BallTouches");
    want_off("PRI_TA", "MatchEpicSaves");
    want_off("PRI_TA", "MatchAerialHits");
    want_off("PRI_TA", "MatchBicycleHits");
    want_off("PRI_TA", "MatchFlipResets");
    want_off("PRI_TA", "MatchCrossbarHits");
    want_off("PRI_TA", "bAutoSkipGoalReplay");
    want_off("PRI_TA", "CameraSettings");
    want_off("PRI_TA", "DodgeInputThreshold");
    want_off("PRI_TA", "SteeringSensitivity");
    want_off("PRI_TA", "AirControlSensitivity");
    want_off("PRI_TA", "PartyLeader");
    want_off("WorldInfo", "TimeDilation");
    want_off("WorldInfo", "bPlayersOnly");
    want_off("WorldInfo", "NetMode");
    want_off("Pawn_X", "GravityScale");
    want_off("ProfileGameplaySave_TA", "bAutoSkipGoalReplay");
    want_off("Controller", "PlayerReplicationInfo");
    want_off("OnlineGameSkill_X", "Playlists");
    want_off("GFxDataStore_X", "Tables");
    uint64 gn = g_g.ru64(b + RVA_GNAMES);
    uint64 go = g_g.ru64(b + RVA_GOBJECTS);
    int32 no = g_g.r32(b + RVA_GOBJECTS + 8);
    if (!valid_ptr(gn) || !valid_ptr(go) || no <= 0 || no > 5000000) return false;
    std::vector<uint64> ob = g_g.read_pointer_array(go, no, 0);
    std::unordered_map<uint64, std::string> cn;
    for (int64 i = 0; i < no; i++) {
        uint64 o = ob[i];
        if (!valid_ptr(o)) continue;
        uint64 c = g_g.ru64(o + O_CLASS);
        if (!valid_ptr(c)) continue;
        if (!cn.contains(c)) cn[c] = name_of(gn, g_g.r32(c + O_NAME));
        std::string kind = cn[c];
        if (kind == "Class") { if (name_of(gn, g_g.r32(o + O_NAME)) == "PlayerController_TA") PCTA_SIZE = static_cast<uint64>(g_g.r32(o + 0x90)); continue; }
        if (kind.find("Property") < 0) continue;
        std::string p = name_of(gn, g_g.r32(o + O_NAME));
        if (!g_want_prop.contains(p)) continue;
        uint64 outer = g_g.ru64(o + 0x40);
        if (!valid_ptr(outer)) continue;
        std::string key = name_of(gn, g_g.r32(outer + O_NAME)) + "." + p;
        if (!g_want.contains(key)) continue;
        g_off[key] = static_cast<uint64>(g_g.r32(o + 0x98));
        if (kind == "BoolProperty") g_msk[key] = g_g.ru32(o + 0xC8);
    }
    std::string missing = "";
    ENG_GAMEPLAYERS = off_of("ENG_GAMEPLAYERS", "Engine.GamePlayers", ENG_GAMEPLAYERS, 0, 0, missing);
    LP_ACTOR = off_of("LP_ACTOR", "Player.Actor", LP_ACTOR, 0, 0, missing);
    PC_CAMERA = off_of("PC_CAMERA", "PlayerController.PlayerCamera", PC_CAMERA, 0, 0, missing);
    PCTA_CAR = off_of("PCTA_CAR", "PlayerController_TA.Car", PCTA_CAR, 0, 0, missing);
    PCTA_VINPUT = off_of("PCTA_VINPUT", "PlayerController_TA.VehicleInput", PCTA_VINPUT, 0, 0, missing);
    PCTA_FLAGS = off_of("PCTA_FLAGS", "PlayerController_TA.bOverrideInput", PCTA_FLAGS, 0, 4, missing);
    PCTA_OVERRIDE = off_of("PCTA_OVERRIDE", "PlayerController_TA.OverrideInput", PCTA_OVERRIDE, 0, 0, missing);
    PCTA_ENGINESHARE = off_of("PCTA_ENGINESHARE", "PlayerController_TA.EngineShare", PCTA_ENGINESHARE, 0, 0, missing);
    CAM_POV = off_of("CAM_POV", "Camera.CameraCache", CAM_POV, 4, 0, missing);
    RB_STATE = off_of("RB_STATE", "RBActor_TA.RBState", RB_STATE, 0, 0, missing);
    V_FLAGS = off_of("V_FLAGS", "Vehicle_TA.bOnGround", V_FLAGS, 0, 16, missing);
    V_INPUT = off_of("V_INPUT", "Vehicle_TA.Input", V_INPUT, 0, 0, missing);
    V_PRI = off_of("V_PRI", "Vehicle_TA.PRI", V_PRI, 0, 0, missing);
    V_BOOST = off_of("V_BOOST", "Vehicle_TA.BoostComponent", V_BOOST, 0, 0, missing);
    V_DODGE = off_of("V_DODGE", "Vehicle_TA.DodgeComponent", V_DODGE, 0, 0, missing);
    V_JUMP = off_of("V_JUMP", "Vehicle_TA.JumpComponent", V_JUMP, 0, 0, missing);
    V_DJUMP = off_of("V_DJUMP", "Vehicle_TA.DoubleJumpComponent", V_DJUMP, 0, 0, missing);
    V_REP_THROTTLE = off_of("V_REP_THROTTLE", "Vehicle_TA.ReplicatedThrottle", V_REP_THROTTLE, 0, 0, missing);
    CAR_GAMEEVENT = off_of("CAR_GAMEEVENT", "Car_TA.GameEvent", CAR_GAMEEVENT, 0, 0, missing);
    COMP_ACTIVE = off_of("COMP_ACTIVE", "CarComponent_TA.bActive", COMP_ACTIVE, 0, 16, missing);
    COMP_REP_ACTIVE = off_of("COMP_REP_ACTIVE", "CarComponent_TA.ReplicatedActive", COMP_REP_ACTIVE, 0, 0, missing);
    BOOST_CUR = off_of("BOOST_CUR", "CarComponent_Boost_TA.CurrentBoostAmount", BOOST_CUR, 0, 0, missing);
    BOOST_UNLIMITED = off_of("BOOST_UNLIMITED", "CarComponent_Boost_TA.UnlimitedBoostRefCount", BOOST_UNLIMITED, 0, 0, missing);
    BOOST_REP = off_of("BOOST_REP", "CarComponent_Boost_TA.ReplicatedBoost", BOOST_REP, 1, 0, missing);
    PRI_TEAM = off_of("PRI_TEAM", "PlayerReplicationInfo.Team", PRI_TEAM, 0, 0, missing);
    PRI_NAME = off_of("PRI_NAME", "PlayerReplicationInfo.PlayerName", PRI_NAME, 0, 0, missing);
    PRI_PING = off_of("PRI_PING", "PlayerReplicationInfo.Ping", PRI_PING, 0, 0, missing);
    PRI_EXACTPING = off_of("PRI_EXACTPING", "PlayerReplicationInfo.ExactPing", PRI_EXACTPING, 0, 0, missing);
    PRI_UNIQUEID = off_of("PRI_UNIQUEID", "PlayerReplicationInfo.UniqueId", PRI_UNIQUEID, 0, 0, missing);
    TEAM_INDEX = off_of("TEAM_INDEX", "TeamInfo.TeamIndex", TEAM_INDEX, 0, 0, missing);
    GE_PRIS = off_of("GE_PRIS", "GameEvent_TA.PRIs", GE_PRIS, 0, 0, missing);
    GE_CARS = off_of("GE_CARS", "GameEvent_TA.Cars", GE_CARS, 0, 0, missing);
    GE_STATE_NAME = off_of("GE_STATE_NAME", "GameEvent_TA.ReplicatedStateName", GE_STATE_NAME, 0, 0, missing);
    GE_BALLS = off_of("GE_BALLS", "GameEvent_Soccar_TA.GameBalls", GE_BALLS, 0, 0, missing);
    GE_TIME_LEFT = off_of("GE_TIME_LEFT", "GameEvent_Soccar_TA.GameTimeRemaining", GE_TIME_LEFT, 0, 0, missing);
    BALL_RADIUS = off_of("BALL_RADIUS", "Ball_TA.Radius", BALL_RADIUS, 0, 0, missing);
    ACT_LOC = off_of("ACT_LOC", "Actor.Location", ACT_LOC, 0, 0, missing);
    ACT_WORLDINFO = off_of("ACT_WORLDINFO", "Actor.WorldInfo", ACT_WORLDINFO, 0, 0, missing);
    PAD_DELAY = off_of("PAD_DELAY", "VehiclePickup_TA.RespawnDelay", PAD_DELAY, 0, 0, missing);
    PAD_REP = off_of("PAD_REP", "VehiclePickup_TA.ReplicatedPickupData", PAD_REP, 8, 0, missing);
    PAD_REP2 = off_of("PAD_REP2", "VehiclePickup_TA.NewReplicatedPickupData", PAD_REP2, 8, 0, missing);
    PAD_AMOUNT = off_of("PAD_AMOUNT", "VehiclePickup_Boost_TA.BoostAmount", PAD_AMOUNT, 0, 0, missing);
    ES_PHYSFRAME = off_of("ES_PHYSFRAME", "EngineShare_TA.PhysicsFrame", ES_PHYSFRAME, 0, 0, missing);
    ES_REPFRAME = off_of("ES_REPFRAME", "EngineShare_TA.ReplicatedPhysicsFrame", ES_REPFRAME, 0, 0, missing);
    HM_CAM_CSA = off_of("HM_CAM_CSA", "Camera_TA.CameraSettings", HM_CAM_CSA, 0, 0, missing);
    CAM_LIMITS = off_of("CAM_LIMITS", "Camera_TA.FOVLimits", CAM_LIMITS, 0, 0, missing);
    CSA_PROFILE = off_of("CSA_PROFILE", "CameraSettingsActor_TA.ProfileSettings", CSA_PROFILE, 0, 0, missing);
    HM_CSA_FLAGS = off_of("HM_CSA_FLAGS", "CameraSettingsActor_TA.bUsingSecondaryCamera", HM_CSA_FLAGS, 0, 1, missing);
    HM_GOALS = off_of("HM_GOALS", "PRI_TA.MatchGoals", HM_GOALS, 0, 0, missing);
    HM_ASSISTS = off_of("HM_ASSISTS", "PRI_TA.MatchAssists", HM_ASSISTS, 0, 0, missing);
    HM_SAVES = off_of("HM_SAVES", "PRI_TA.MatchSaves", HM_SAVES, 0, 0, missing);
    PRI_DEMOS = off_of("PRI_DEMOS", "PRI_TA.MatchDemolishes", PRI_DEMOS, 0, 0, missing);
    PRI_TOUCHES = off_of("PRI_TOUCHES", "PRI_TA.BallTouches", PRI_TOUCHES, 0, 0, missing);
    PRI_EPIC = off_of("PRI_EPIC", "PRI_TA.MatchEpicSaves", PRI_EPIC, 0, 0, missing);
    PRI_AERIAL = off_of("PRI_AERIAL", "PRI_TA.MatchAerialHits", PRI_AERIAL, 0, 0, missing);
    PRI_BICYCLE = off_of("PRI_BICYCLE", "PRI_TA.MatchBicycleHits", PRI_BICYCLE, 0, 0, missing);
    PRI_RESETS = off_of("PRI_RESETS", "PRI_TA.MatchFlipResets", PRI_RESETS, 0, 0, missing);
    PRI_CROSSBAR = off_of("PRI_CROSSBAR", "PRI_TA.MatchCrossbarHits", PRI_CROSSBAR, 0, 0, missing);
    PRI_FLAGS = off_of("PRI_FLAGS", "PRI_TA.bAutoSkipGoalReplay", PRI_FLAGS, 0, 33554432, missing);
    PRI_CAMSET = off_of("PRI_CAMSET", "PRI_TA.CameraSettings", PRI_CAMSET, 0, 0, missing);
    PRI_DODGEDZ = off_of("PRI_DODGEDZ", "PRI_TA.DodgeInputThreshold", PRI_DODGEDZ, 0, 0, missing);
    PRI_STEERSENS = off_of("PRI_STEERSENS", "PRI_TA.SteeringSensitivity", PRI_STEERSENS, 0, 0, missing);
    PRI_AIRSENS = off_of("PRI_AIRSENS", "PRI_TA.AirControlSensitivity", PRI_AIRSENS, 0, 0, missing);
    PRI_PARTY = off_of("PRI_PARTY", "PRI_TA.PartyLeader", PRI_PARTY, 0, 0, missing);
    WI_TIMEDIL = off_of("WI_TIMEDIL", "WorldInfo.TimeDilation", WI_TIMEDIL, 0, 0, missing);
    WI_FLAGS = off_of("WI_FLAGS", "WorldInfo.bPlayersOnly", WI_FLAGS, 0, 512, missing);
    WI_NETMODE = off_of("WI_NETMODE", "WorldInfo.NetMode", WI_NETMODE, 0, 0, missing);
    PAWN_GRAVSCALE = off_of("PAWN_GRAVSCALE", "Pawn_X.GravityScale", PAWN_GRAVSCALE, 0, 0, missing);
    PGS_FLAGS = off_of("PGS_FLAGS", "ProfileGameplaySave_TA.bAutoSkipGoalReplay", PGS_FLAGS, 0, 2048, missing);
    CTRL_PRI = off_of("CTRL_PRI", "Controller.PlayerReplicationInfo", CTRL_PRI, 0, 0, missing);
    OGS_PLAYLISTS = off_of("OGS_PLAYLISTS", "OnlineGameSkill_X.Playlists", OGS_PLAYLISTS, 0, 0, missing);
    DS_TABLES = off_of("DS_TABLES", "GFxDataStore_X.Tables", DS_TABLES, 0, 0, missing);
    CL_OFF = {HM_GOALS, HM_SAVES, PRI_DEMOS, PRI_TOUCHES, PRI_EPIC, PRI_AERIAL, PRI_BICYCLE, PRI_RESETS, PRI_CROSSBAR};
    std::vector<std::string> need = {"ENG_GAMEPLAYERS", "LP_ACTOR", "PC_CAMERA", "PCTA_CAR", "PCTA_FLAGS", "PCTA_OVERRIDE", "CAM_POV", "RB_STATE", "V_FLAGS", "V_PRI", "V_BOOST", "CAR_GAMEEVENT", "BOOST_CUR", "GE_CARS", "GE_BALLS", "GE_PRIS", "ACT_LOC"};
    bool core = true;
    for (int64 i = 0; i < need.size(); i++) if ((missing + " ").find(" " + need[i] + " ") >= 0) core = false;
    g_off_msg = missing.size() == 0 ? "offsets ok" : "offsets not found:" + missing;
    println("[odyssey] " + g_off_msg);
    return core;
}

std::string ge_state() {
    if (!valid_ptr(g_ge)) return "";
    return name_of(g_g.ru64(g_base + RVA_GNAMES), g_g.r32(g_ge + GE_STATE_NAME));
}

void scan_pads() {
    uint64 gn = g_g.ru64(g_base + RVA_GNAMES);
    uint64 go = g_g.ru64(g_base + RVA_GOBJECTS);
    int32 no = g_g.r32(g_base + RVA_GOBJECTS + 8);
    if (!valid_ptr(gn) || !valid_ptr(go) || no <= 0 || no > 2000000) return;
    std::vector<uint64> ob = g_g.read_pointer_array(go, no, 0);
    std::vector<Pad> out;
    for (int64 i = 0; i < no; i++) {
        uint64 o = ob[i];
        if (!valid_ptr(o)) continue;
        uint64 c = g_g.ru64(o + O_CLASS);
        if (!g_cls_name.contains(c)) g_cls_name[c] = name_of(gn, g_g.r32(c + O_NAME));
        if (g_cls_name[c] != "VehiclePickup_Boost_TA") continue;
        float64 x = g_g.rf32(o + ACT_LOC); float64 y = g_g.rf32(o + ACT_LOC + 4); float64 z = g_g.rf32(o + ACT_LOC + 8);
        float64 delay = g_g.rf32(o + PAD_DELAY);
        if (delay <= 0.5 || (abs(x) < 1.0 && abs(y) < 1.0 && abs(z) < 1.0)) continue;
        bool merged = false;
        for (int64 k = 0; k < out.size(); k++) {
            if (abs(out[k].x - x) < 60.0 && abs(out[k].y - y) < 60.0) { if (out[k].b == 0) out[k].b = o; merged = true; break; }
        }
        if (merged) continue;
        Pad p;
        p.a = o; p.b = 0; p.x = x; p.y = y; p.z = z;
        p.delay = delay; p.big = delay > 7.0;
        p.picked = false; p.t_pick = 0; p.known = false; p.sig = 0xFFFFFFFFu;
        out.push_back(p);
    }
    g_pad_m.lock();
    g_pads = out;
    g_pad_m.unlock();
}

uint32 pad_sig(uint64 o) {
    if (o == 0) return 0;
    uint32 a = g_g.ru8(o + PAD_REP) & 1u;
    uint32 b = g_g.ru8(o + PAD_REP2);
    return (b << 1) | a;
}
bool pad_taken(uint64 o) {
    if (o == 0) return false;
    return (g_g.ru8(o + PAD_REP2) & 1u) != 0 || (g_g.ru8(o + PAD_REP) & 1u) != 0;
}
void update_pads(int64 now) {
    g_pad_m.lock();
    for (int64 i = 0; i < g_pads.size(); i++) {
        bool taken = pad_taken(g_pads[i].a) || pad_taken(g_pads[i].b);
        uint32 s = pad_sig(g_pads[i].a) | (pad_sig(g_pads[i].b) << 16);
        if (taken && !g_pads[i].picked) {
            g_pads[i].t_pick = now;
            g_pads[i].known = g_pads[i].sig != 0xFFFFFFFFu;
        }
        if (!taken) g_pads[i].known = false;
        g_pads[i].picked = taken;
        g_pads[i].sig = s;
    }
    g_pad_m.unlock();
}

struct V3 { float64 x; float64 y; float64 z; };
V3 v3(float64 x, float64 y, float64 z) { V3 r; r.x = x; r.y = y; r.z = z; return r; }
V3 vadd(V3 a, V3 b) { return v3(a.x + b.x, a.y + b.y, a.z + b.z); }
V3 vsub(V3 a, V3 b) { return v3(a.x - b.x, a.y - b.y, a.z - b.z); }
V3 vmul(V3 a, float64 k) { return v3(a.x * k, a.y * k, a.z * k); }
float64 vdot(V3 a, V3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
V3 vcross(V3 a, V3 b) { return v3(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x); }
float64 vlen(V3 a) { return sqrt(a.x * a.x + a.y * a.y + a.z * a.z); }
V3 vnorm(V3 a) { float64 l = vlen(a); if (l < 1e-9) return v3(0.0, 0.0, 0.0); return v3(a.x / l, a.y / l, a.z / l); }
V3 vflat(V3 a) { return v3(a.x, a.y, 0.0); }
const float64 PH_G = -650.0;
const float64 PH_JUMP_IMPULSE = 291.67;
const float64 PH_JUMP_ACC = 1458.33;
const float64 PH_JUMP_HOLD = 0.2;
const float64 PH_DJUMP = 292.0;
const float64 PH_BOOST_AIR = 1058.33;
const float64 PH_BOOST_GROUND = 991.67;
const float64 PH_MAX_SPEED = 2300.0;
const float64 PH_MAX_SPIN = 5.5;
const float64 PH_FLIP_TIME = 0.65;
const float64 PH_T_PITCH = 12.15; const float64 PH_T_YAW = 8.92; const float64 PH_T_ROLL = 36.08;
const float64 PH_D_PITCH = 2.80; const float64 PH_D_YAW = 1.89; const float64 PH_D_ROLL = 4.47;

float64 ph_throttle_acc(float64 v) {
    if (v < 1400.0) return 1600.0 - 1.0286 * v;
    if (v < 1410.0) return 160.0;
    return 0.0;
}
float64 ph_speed_after(float64 v0, float64 t, float64 boost) {
    float64 v = v0; float64 b = boost; float64 dt = 1.0 / 120.0; float64 tt = 0.0;
    while (tt < t) {
        float64 a = ph_throttle_acc(v);
        if (b > 0.0) { a = a + PH_BOOST_GROUND; b = b - 33.3 * dt; }
        v = v + a * dt; if (v > PH_MAX_SPEED) v = PH_MAX_SPEED;
        tt = tt + dt;
    }
    return v;
}
V3 ph_dodge_dv(float64 fwd, float64 side, float64 vf) {
    float64 l = sqrt(fwd * fwd + side * side);
    if (l < 1e-6) return v3(0.0, 0.0, 0.0);
    float64 x = fwd / l * 500.0; float64 y = side / l * 500.0;
    float64 r = min(abs(vf) / PH_MAX_SPEED, 1.0);
    if (x < 0.0) x = x * (16.0 / 15.0) * (1.0 + 1.5 * r);
    y = y * (1.0 + 0.9 * r);
    return v3(x, y, 0.0);
}
float64 ph_hit_speed(float64 car_speed) { return car_speed * (1.444 - 0.0544 * car_speed / 1000.0); }
float64 ph_turn_time(float64 ang, float64 T) {
    float64 a = abs(ang);
    float64 w_peak = sqrt(a * T);
    if (w_peak <= PH_MAX_SPIN) return 2.0 * w_peak / T;
    float64 t_acc = PH_MAX_SPIN / T; float64 a_acc = 0.5 * T * t_acc * t_acc;
    return 2.0 * t_acc + (a - 2.0 * a_acc) / PH_MAX_SPIN;
}
V3 ph_ballistic(V3 p, V3 v, float64 t) { return vadd(vadd(p, vmul(v, t)), v3(0.0, 0.0, 0.5 * PH_G * t * t)); }
float64 ph_jump_apex(float64 hold) {
    int64 ht = static_cast<int64>(min(max(hold, 0.0), PH_JUMP_HOLD) * 120.0 + 0.5);
    float64 dt = 1.0 / 120.0; float64 v = 296.0; float64 z = 0.0; float64 zmax = 0.0;
    for (int64 t = 1; t < 400; t++) {
        bool held = t < ht;
        float64 a = held ? ((t < 7 ? 1060.0 : PH_JUMP_ACC) + PH_G) : PH_G;
        if (t > 1) v = v + a * dt;
        z = z + v * dt; if (z > zmax) zmax = z;
        if (v < 0.0 && !held) break;
    }
    return zmax;
}

const float64 BOOST_AIR = 1058.33;
const float64 BOOST_PER_S = 33.3;
const float64 CAR_NOSE = 35.0;

struct Me {
    V3 p; V3 v; V3 w; V3 f; V3 r; V3 u;
    bool ground; bool jumped; bool dj;
    float64 boost; int64 team;
};
struct Ctl {
    float64 th; float64 st; float64 pi; float64 ya; float64 ro; float64 df; float64 dr;
    bool jump; bool boost; bool hb;
};
Ctl ctl0() {
    Ctl c;
    c.th = 0.0; c.st = 0.0; c.pi = 0.0; c.ya = 0.0; c.ro = 0.0; c.df = 0.0; c.dr = 0.0;
    c.jump = false; c.boost = false; c.hb = false;
    return c;
}

bool read_me(Me& m) {
    RBS s = g_g.__rvm<RBS>(g_car + RB_STATE);
    if (!is_finite(s.px) || abs(s.px) > 20000.0) return false;
    float64 x = s.qx; float64 y = s.qy; float64 z = s.qz; float64 w = s.qw;
    m.f = v3(1.0 - 2.0 * (y * y + z * z), 2.0 * (x * y + w * z), 2.0 * (x * z - w * y));
    m.r = v3(2.0 * (x * y - w * z), 1.0 - 2.0 * (x * x + z * z), 2.0 * (y * z + w * x));
    m.u = v3(2.0 * (x * z + w * y), 2.0 * (y * z - w * x), 1.0 - 2.0 * (x * x + y * y));
    m.p = v3(s.px, s.py, s.pz); m.v = v3(s.vx, s.vy, s.vz); m.w = v3(s.wx, s.wy, s.wz);
    uint32 fl = g_g.ru32(g_car + V_FLAGS);
    m.ground = (fl & 0x10u) != 0;
    m.jumped = (fl & 0x4u) != 0;
    m.dj = (fl & 0x8u) != 0;
    uint64 bc = g_g.ru64(g_car + V_BOOST);
    m.boost = valid_ptr(bc) ? static_cast<float64>(g_g.rf32(bc + BOOST_CUR)) * 100.0 : 0.0;
    if (valid_ptr(bc) && g_g.r32(bc + BOOST_UNLIMITED) > 0) m.boost = 100.0;
    m.team = car_team(g_car);
    return true;
}

bool g_ov_on = false;
float64 g_user_th = 0.0;
float64 g_user_st = 0.0;
uint32 user_flags() { return g_g.ru32(g_pc + PCTA_FLAGS); }
bool user_jump() { return (user_flags() & 0x8u) != 0; }
bool user_boost() { return (user_flags() & 0x10u) != 0; }
bool user_hb() { return (user_flags() & 0x20u) != 0; }
void ov_write(Ctl c) {
    uint64 o = g_pc + PCTA_OVERRIDE;
    wsf32(o, static_cast<float32>(clamp(c.th, -1.0, 1.0)));
    wsf32(o + 4, static_cast<float32>(clamp(c.st, -1.0, 1.0)));
    wsf32(o + 8, static_cast<float32>(clamp(c.pi, -1.0, 1.0)));
    wsf32(o + 12, static_cast<float32>(clamp(c.ya, -1.0, 1.0)));
    wsf32(o + 16, static_cast<float32>(clamp(c.ro, -1.0, 1.0)));
    wsf32(o + 20, static_cast<float32>(clamp(c.df, -1.0, 1.0)));
    wsf32(o + 24, static_cast<float32>(clamp(c.dr, -1.0, 1.0)));
    uint32 bits = 0;
    if (c.hb) bits = bits | 0x1u;
    if (c.jump) bits = bits | 0x2u;
    if (c.boost) bits = bits | 0xCu;
    wsu32(o + 0x1C, bits);
    uint32 f = g_g.ru32(g_pc + PCTA_FLAGS);
    if ((f & 0x4u) == 0) wsu32(g_pc + PCTA_FLAGS, f | 0x4u);
    g_ov_on = true;
}
void ov_release() {
    if (!g_ov_on) return;
    if (valid_ptr(g_pc)) {
        uint64 o = g_pc + PCTA_OVERRIDE;
        for (int64 i = 0; i < 7; i++) wsf32(o + static_cast<uint64>(i) * 4, 0.0f);
        wsu32(o + 0x1C, 0);
        wsu32(g_pc + PCTA_FLAGS, g_g.ru32(g_pc + PCTA_FLAGS) & ~0x4u);
    }
    g_ov_on = false;
}
void sample_user() {
    if (g_ov_on || !valid_ptr(g_pc)) return;
    g_user_th = g_g.rf32(g_pc + PCTA_VINPUT);
    g_user_st = g_g.rf32(g_pc + PCTA_VINPUT + 4);
}
Ctl ctl_user() {
    Ctl c = ctl0();
    c.th = g_user_th; c.st = g_user_st;
    c.jump = user_jump(); c.boost = user_boost(); c.hb = user_hb();
    return c;
}

void orient(Me& m, V3 tf, V3 tu, float64 gain, Ctl& c) {
    tf = vnorm(tf);
    if (vlen(tf) < 0.5) tf = m.f;
    tu = vsub(tu, vmul(tf, vdot(tu, tf)));
    if (vlen(tu) < 0.1) tu = vsub(m.u, vmul(tf, vdot(m.u, tf)));
    tu = vnorm(tu);
    V3 tr = vcross(tu, tf);
    V3 sk = vmul(vadd(vadd(vcross(m.f, tf), vcross(m.r, tr)), vcross(m.u, tu)), 0.5);
    float64 tr_ = vdot(m.f, tf) + vdot(m.r, tr) + vdot(m.u, tu);
    float64 ang = acos(clamp((tr_ - 1.0) * 0.5, -1.0, 1.0));
    float64 sn = vlen(sk);
    V3 e = sk;
    if (sn > 0.05) e = vmul(sk, ang / sn);
    else if (ang > 1.5) {
        float64 qxx = tf.x * m.f.x + tr.x * m.r.x + tu.x * m.u.x;
        float64 qyy = tf.y * m.f.y + tr.y * m.r.y + tu.y * m.u.y;
        float64 qzz = tf.z * m.f.z + tr.z * m.r.z + tu.z * m.u.z;
        V3 ax = v3(sqrt(max(0.0, (qxx + 1.0) * 0.5)), sqrt(max(0.0, (qyy + 1.0) * 0.5)), sqrt(max(0.0, (qzz + 1.0) * 0.5)));
        if (vlen(ax) < 0.1) ax = m.f;
        e = vmul(vnorm(ax), ang);
    }
    float64 kp = 36.0 * gain;
    float64 kd = 8.0 * sqrt(gain);
    float64 af = kp * vdot(e, m.f) - kd * vdot(m.w, m.f);
    float64 ar = kp * vdot(e, m.r) - kd * vdot(m.w, m.r);
    float64 au = kp * vdot(e, m.u) - kd * vdot(m.w, m.u);
    c.ro = clamp(af * gv("sg_roll") / 27.0, -1.0, 1.0);
    c.pi = clamp(ar * gv("sg_pitch") / 13.3, -1.0, 1.0);
    c.ya = clamp(au * gv("sg_yaw") / 9.7, -1.0, 1.0);
}
void drive_to(Me& m, V3 t, float64 vdes, bool allow_boost, Ctl& c) {
    V3 d = vsub(t, m.p);
    float64 lx = vdot(d, m.f); float64 ly = vdot(d, m.r);
    float64 ang = atan2(ly, lx);
    float64 vf = vdot(m.v, m.f);
    c.st = clamp(ang * 2.6, -1.0, 1.0);
    c.hb = abs(ang) > 1.35 && vf > 400.0;
    if (vdes < 0.0) {
        c.th = 1.0;
        c.boost = allow_boost && abs(ang) < 0.3 && vf < 2280.0;
    } else {
        float64 err = vdes - vf;
        if (err > 0.0) { c.th = 1.0; c.boost = allow_boost && err > 260.0 && abs(ang) < 0.35; }
        else if (err < -160.0) c.th = -1.0;
        else c.th = 0.03;
    }
}

std::vector<float64> g_bpx; std::vector<float64> g_bpy; std::vector<float64> g_bpz;
std::vector<int64> g_bpb;
int64 g_bp_t = 0;
int64 g_bp_goal = -1;
bool bot_predict(int64 now) {
    if (now - g_bp_t < 16 && g_bpx.size() > 0) return true;
    if (!valid_ptr(g_ge)) return false;
    uint64 ba = g_g.ru64(g_ge + GE_BALLS);
    if (g_g.r32(g_ge + GE_BALLS + 8) <= 0) return false;
    uint64 b = g_g.ru64(ba);
    if (!valid_ptr(b)) return false;
    RBS r = g_g.__rvm<RBS>(b + RB_STATE);
    if (!is_finite(r.px) || abs(r.px) > 20000.0) return false;
    int64 land = 0; int64 gs = 0;
    g_bp_goal = sim_core(r.px, r.py, r.pz, r.vx, r.vy, r.vz, r.wx, r.wy, r.wz, 4.5, g_bpx, g_bpy, g_bpz, g_bpb, land, gs);
    g_bp_t = now;
    return g_bpx.size() > 0;
}
V3 bp_at(int64 i) {
    int64 n = g_bpx.size();
    if (i < 0) i = 0;
    if (i >= n) i = n - 1;
    return v3(g_bpx[i], g_bpy[i], g_bpz[i]);
}
int64 bp_index(int64 t_abs) { return static_cast<int64>(static_cast<float64>(t_abs - g_bp_t) / (SIM_DT * 1000.0)) - 1; }

V3 enemy_goal(int64 team) { return v3(0.0, team == 1 ? -5250.0 : 5250.0, 320.0); }
V3 aim_dir(Me& m, V3 b, bool to_goal) {
    V3 straight = vnorm(vsub(b, m.p));
    if (to_goal) {
        V3 d = vnorm(vsub(enemy_goal(m.team), b));
        if (vdot(d, straight) < -0.2) return straight;
        return d;
    }
    return straight;
}

float64 reach_dist(float64 v0, float64 boost, float64 t) {
    float64 v = max(0.0, v0); float64 d = 0.0; float64 b = boost;
    float64 dt = 1.0 / 60.0;
    float64 tt = 0.0;
    while (tt < t) {
        float64 a = 0.0;
        if (v < 1400.0) a = 1600.0 - v * (1440.0 / 1400.0);
        else if (v < 1410.0) a = 160.0 * (1410.0 - v) / 10.0;
        if (b > 0.0) { a = a + 991.667; b = b - BOOST_PER_S * dt; }
        v = min(2300.0, v + a * dt);
        d = d + v * dt;
        tt = tt + dt;
    }
    return d;
}

const float64 JUMP_IMPULSE = 292.0;
const float64 JUMP_HOLD_ACC = 1458.0;
const float64 JUMP_HOLD_T = 0.2;

void takeoff_state(Me& m, bool fast, V3& p1, V3& v1) {
    float64 t = JUMP_HOLD_T;
    V3 g = v3(0.0, 0.0, GRAV);
    float64 dv = JUMP_IMPULSE + JUMP_HOLD_ACC * t + (fast ? JUMP_IMPULSE : 0.0);
    V3 dp = vmul(m.u, JUMP_IMPULSE * t + 0.5 * JUMP_HOLD_ACC * t * t);
    p1 = vadd(vadd(vadd(m.p, vmul(m.v, t)), dp), vmul(g, 0.5 * t * t));
    v1 = vadd(vadd(m.v, vmul(m.u, dv)), vmul(g, t));
}

float64 aerial_need(Me& m, V3 T, float64 tau) {
    if (tau < 0.05) return -1.0;
    V3 p0 = m.p; V3 v0 = m.v;
    float64 tb = tau;
    if (m.ground) {
        if (tau < JUMP_HOLD_T + 0.15) return -1.0;
        takeoff_state(m, S("ab_fast"), p0, v0);
        tb = tau - JUMP_HOLD_T;
    }
    V3 g = v3(0.0, 0.0, GRAV);
    V3 delta = vsub(vsub(vsub(T, p0), vmul(v0, tb)), vmul(g, 0.5 * tb * tb));
    return 2.0 * vlen(delta) / (tb * tb);
}

struct Pick { bool ok; bool air; int64 i; float64 tau; V3 T; V3 B; };
V3 contact_point(Me& m, V3 B, int64 mode, bool to_goal) {
    V3 a = aim_dir(m, B, to_goal);
    if (mode == 2) { V3 ad = vnorm(vadd(vmul(vnorm(vflat(a)), 0.5), v3(0.0, 0.0, 0.87))); return vsub(B, vmul(ad, BALL_R + CAR_NOSE + 10.0)); }
    if (mode == 1) return vsub(B, vmul(vnorm(vsub(B, m.p)), BALL_R + gv("rs_reach")));
    return vsub(B, vmul(a, BALL_R + CAR_NOSE));
}
Pick pick_target(Me& m, bool allow_ground, bool allow_air, bool to_goal, int64 mode, int64 now, float64 min_tau) {
    Pick k;
    k.ok = false; k.air = false; k.i = -1; k.tau = 0.0; k.T = v3(0.0, 0.0, 0.0); k.B = k.T;
    int64 n = g_bpx.size();
    if (n == 0) return k;
    float64 age = static_cast<float64>(now - g_bp_t) / 1000.0;
    float64 vf = vdot(m.v, m.f);
    float64 maxacc = BOOST_AIR * gv("ab_margin");
    for (int64 i = 0; i < n; i = i + 2) {
        float64 tau = static_cast<float64>(i + 1) * SIM_DT - age;
        if (tau < min_tau) continue;
        V3 B = bp_at(i);
        if (allow_ground && B.z < 170.0 && m.ground) {
            V3 a = aim_dir(m, B, to_goal);
            V3 T = vsub(B, vmul(vnorm(vflat(a)), BALL_R + CAR_NOSE));
            T.z = 17.0;
            V3 d = vsub(T, m.p);
            float64 ang = abs(atan2(vdot(d, m.r), vdot(d, m.f)));
            float64 tt = tau - ang * 0.32;
            if (tt > 0.05 && reach_dist(vf, m.boost, tt) >= vlen(vflat(d))) {
                k.ok = true; k.air = false; k.i = i; k.tau = tau; k.T = T; k.B = B;
                return k;
            }
        }
        if (allow_air && B.z > 200.0) {
            V3 T = contact_point(m, B, mode, to_goal);
            float64 need = aerial_need(m, T, tau);
            if (need >= 0.0 && need < maxacc) {
                float64 boost_need = (need / BOOST_AIR) * tau * BOOST_PER_S + 4.0;
                if (boost_need <= m.boost) {
                    k.ok = true; k.air = true; k.i = i; k.tau = tau; k.T = T; k.B = B;
                    return k;
                }
            }
        }
    }
    return k;
}

bool g_bt_on = false;
float64 g_bt_x = 0.0; float64 g_bt_y = 0.0; float64 g_bt_z = 0.0;
float64 g_bt_tau = 0.0;
bool g_bot_active = false;
std::string g_bot_state = "idle";
mutex g_bs_m;
void bot_state_set(const std::string& v) { g_bs_m.lock(); g_bot_state = v; g_bs_m.unlock(); }
std::string bot_state_get() { g_bs_m.lock(); std::string r = g_bot_state; g_bs_m.unlock(); return r; }
void bt_set(V3 t, float64 tau) { g_bt_on = true; g_bt_x = t.x; g_bt_y = t.y; g_bt_z = t.z; g_bt_tau = tau; }

void recover_orient(Me& m, float64 gain, Ctl& c) {
    V3 tf = m.f;
    if (vlen(vflat(m.v)) > 350.0) tf = vflat(m.v);
    tf = vnorm(vflat(tf));
    if (vlen(tf) < 0.5) tf = v3(1.0, 0.0, 0.0);
    orient(m, tf, v3(0.0, 0.0, 1.0), gain, c);
}

float64 g_rs_err = 0.0;
const float64 RS_POSE = 0.65;
int64 ab_phase = 0;
int64 ab_t_hit = 0;
bool ab_air = false;
int64 ab_jump_t = 0;
int64 ab_dodge_t = 0;
bool ab_dodge_ground = false;
int64 ab_select_t = 0;
int64 ab_bad_t = 0;
float64 g_ab_face = 0.0; float64 g_ab_dlen = 0.0; float64 g_ab_need = 0.0;
bool ab_fin = false;
void ab_reset() { ab_phase = 0; ab_t_hit = 0; ab_bad_t = 0; ab_fin = false; }
void start_dodge(Me& m, int64 now) { ab_phase = 4; ab_dodge_t = now; ab_dodge_ground = m.ground; }

const int64 DR_IDLE = 0; const int64 DR_SETUP = 1; const int64 DR_R1 = 2; const int64 DR_R1_OK = 3; const int64 DR_FLIP1 = 4;
const int64 DR_R2 = 5; const int64 DR_R2_OK = 6; const int64 DR_SHOT = 7; const int64 DR_RECOVER = 8; const int64 DR_FAILED = 9;
const float64 DR_DC = 100.0;
int64 g_dr_state = 0; int64 g_dr_t = 0; int64 g_dr_f = 0; int64 g_dr_last = 0; int64 g_dr_t0 = 0;
bool g_dr_pused = false;
bool g_dr_burn = false;
bool g_dr_backup = false;
int64 g_dr_sub = 0; int64 g_dr_subf = 0;
bool g_dr_shot_go = false; bool g_dr_shot_dodged = false; bool g_dr_flick = false; int64 g_dr_flicks = 0;
int64 g_dr_resets = 0;
std::string g_dr_why = "";
std::string g_dr_last_result = "";
int64 g_dr_tries = 0; int64 g_dr_r1 = 0; int64 g_dr_r2 = 0; int64 g_dr_shots = 0; int64 g_dr_boostf = 0;
float64 g_dr_v1 = 0.0; float64 g_dr_v2 = 0.0; float64 g_dr_r1_s = 0.0; float64 g_dr_gap_s = 0.0;
float64 g_dr_d = 0.0; float64 g_dr_close = 0.0;
float64 g_dr_ex = 0.0; float64 g_dr_ey = 0.0; float64 g_dr_ez = 0.0;
bool g_dr_flip_neutral = false;
std::string dr_name(int64 st) {
    if (st == DR_IDLE) return "idle";
    if (st == DR_SETUP) return "setup";
    if (st == DR_R1) return "reset 1 approach";
    if (st == DR_R1_OK) return "reset 1 confirmed";
    if (st == DR_R2) return "reset 2 approach";
    if (st == DR_R2_OK) return "reset 2 confirmed";
    if (st == DR_SHOT) return "shot";
    if (st == DR_RECOVER) return "recovery";
    return "failed";
}

bool dr_ball(V3& p, V3& v) {
    if (!valid_ptr(g_ge)) return false;
    uint64 ba = g_g.ru64(g_ge + GE_BALLS);
    if (!valid_ptr(ba) || g_g.r32(g_ge + GE_BALLS + 8) <= 0) return false;
    uint64 b = g_g.ru64(ba);
    if (!valid_ptr(b)) return false;
    RBS r = g_g.__rvm<RBS>(b + RB_STATE);
    if (!is_finite(r.px) || abs(r.px) > 20000.0) return false;
    p = v3(r.px, r.py, r.pz); v = v3(r.vx, r.vy, r.vz);
    return true;
}
bool dr_clear(Me& m) { return m.p.z > 160.0 && m.p.z < 1880.0 && abs(m.p.x) < 3880.0 && abs(m.p.y) < 4960.0; }
float64 dr_time_to(float64 z, float64 vz, float64 zmin) {
    if (z <= zmin && vz <= 0.0) return 0.0;
    float64 a = 0.5 * GRAV;
    float64 disc = vz * vz - 4.0 * a * (z - zmin);
    if (disc < 0.0) return 0.0;
    return (-vz - sqrt(disc)) / (2.0 * a);
}
void dr_go(int64 st, int64 now, const std::string& why) {
    if (S("dr_log")) println(std::format("[double reset] {} -> {}{}", dr_name(g_dr_state), dr_name(st), why.size() > 0 ? std::string(": ") + why : std::string("")));
    if (st == DR_FAILED || st == DR_RECOVER) {
        g_dr_why = why;
        g_dr_last_result = std::format("{}, {} reset{}: {}", st == DR_FAILED ? "failed" : "done", g_dr_resets, g_dr_resets == 1 ? "" : "s", why);
    }
    g_dr_state = st; g_dr_t = now; g_dr_f = phys_frame(); g_dr_burn = false; g_dr_sub = 0; g_dr_shot_go = false; g_dr_shot_dodged = false;
}

const float64 DR_UNDER_H = 300.0;
bool dr_get_under(Me& m, V3 pb, V3 vb, Ctl& c) {
    V3 q = vsub(m.p, pb);
    V3 n = vnorm(q);
    if (n.z < -0.5) return false;
    V3 w = vsub(m.v, vb);
    V3 tgt = v3(0.0, 0.0, -DR_UNDER_H);
    V3 err = vsub(tgt, q); float64 el = vlen(err);
    float64 s_ = clamp(-vdot(q, err) / max(el * el, 1.0), 0.0, 1.0);
    V3 closest = vadd(q, vmul(err, s_));
    if (vlen(closest) < 170.0) { V3 side = vsub(q, v3(0.0, 0.0, q.z)); if (vlen(side) < 1.0) side = m.r; err = vsub(vadd(vmul(vnorm(side), 230.0), v3(0.0, 0.0, -120.0)), q); el = vlen(err); }
    float64 sp = min(1100.0, sqrt(2.0 * 700.0 * el));
    V3 e = vsub(vmul(vnorm(err), sp), w);
    float64 elen = vlen(e);
    c.th = 0.0; c.jump = false; c.hb = false;
    if (elen > 80.0) { V3 ed = vnorm(e); orient(m, ed, vmul(n, 1.0), 2.0, c); c.boost = vdot(m.f, ed) > 0.82; }
    else { orient(m, m.f, v3(0.0, 0.0, -1.0), 2.0, c); c.boost = false; }
    if (c.boost) g_dr_boostf++;
    g_dr_d = vlen(q); g_dr_close = -vdot(w, n); g_dr_burn = true;
    bt_set(vadd(pb, tgt), 0.0);
    return true;
}
void dr_dock(Me& m, V3 pb, V3 vb, float64 vc, bool strict, Ctl& c) {
    float64 DR_POSE_D = DR_DC + vc * gv("dr_pose_t");
    V3 q = vsub(m.p, pb);
    float64 d = vlen(q);
    V3 n = vnorm(q);
    V3 w = vsub(m.v, vb);
    float64 closing = -vdot(w, n);
    float64 want = vc + sqrt(2.0 * gv("dr_brake") * max(0.0, d - DR_POSE_D - max(closing, 0.0) * gv("dr_turn")));
    if (want > gv("dr_vmax")) want = gv("dr_vmax");
    V3 e = vsub(vmul(n, -want), w);
    float64 e_rad = vdot(e, n);
    V3 e_lat = vsub(e, vmul(n, e_rad));
    float64 el = vlen(e);
    bool inner = d < DR_POSE_D;
    bool hold_pose = inner && (strict || closing > 0.4 * vc);
    if (g_dr_burn) { if (el < 45.0 || hold_pose) g_dr_burn = false; }
    else if (!hold_pose && el > 90.0) g_dr_burn = true;
    c.th = 0.0; c.jump = false; c.hb = false;
    if (g_dr_burn) {
        V3 ed = vnorm(e);
        orient(m, ed, n, 2.2, c);
        c.boost = vdot(m.f, ed) > 0.82;
    } else {
        V3 tf = vsub(m.f, vmul(n, vdot(m.f, n)));
        if (vlen(tf) < 0.2) tf = vsub(m.r, vmul(n, vdot(m.r, n)));
        float64 ll = vlen(e_lat);
        if (ll > 35.0) tf = vnorm(e_lat);
        orient(m, tf, n, 1.6, c);
        V3 w_lat = vsub(w, vmul(n, vdot(w, n)));
        c.boost = ll > 35.0 && ll < 400.0 && vlen(w_lat) < 450.0 && vdot(m.u, n) > 0.85 && vdot(m.f, vnorm(e_lat)) > 0.9;
    }
    if (c.boost) g_dr_boostf++;
    g_dr_d = d; g_dr_close = closing; g_dr_ex = e.x; g_dr_ey = e.y; g_dr_ez = e.z;
    bt_set(pb, max(0.0, (d - DR_DC) / max(closing, 50.0)));
}

const float64 DR_HV_TD = 0.42; const float64 DR_HV_PK = 0.7; const int64 DR_HV_CANCEL = 80; const float64 DR_HV_GAIN = 3.0;
float64 g_hv_fx = 1.0; float64 g_hv_fy = 0.0; int64 g_hv_pt = 0; int64 g_hv_fc = -1; bool g_hv_pop = false; bool g_dr_spent = false; bool g_dr_left = false;
int64 g_dr_spent_f = 0; bool g_dr_spent_clear = false;
void dr_hover_plan(Me& m, V3 pb, V3 vb) {
    V3 f0 = vnorm(vflat(m.f));
    if (vlen(f0) < 0.5) f0 = vnorm(vflat(m.u));
    g_hv_fx = f0.x; g_hv_fy = f0.y;
    float64 x0 = vdot(vsub(m.p, pb), f0); float64 v0 = vdot(vsub(m.v, vb), f0); float64 vfwd = vdot(m.v, f0);
    float64 td = DR_HV_TD; float64 best = 1e9; float64 bp_ = 0.0;
    for (int64 i = 0; i <= static_cast<int64>(td * 120.0); i++) {
        float64 P = static_cast<float64>(i) / 120.0;
        float64 I = 533.3 * (1.0 + 1.5 * min(abs(vfwd + 1058.0 * P) / 2300.0, 1.0));
        float64 x = x0 + v0 * td + 529.0 * P * P + 1058.0 * P * (td - P);
        float64 v = v0 + 1058.0 * P - I;
        if (v > 0.0) continue;
        x = x - v * v / 2116.0;
        if (abs(x) < best) { best = abs(x); bp_ = P; }
    }
    g_hv_pt = static_cast<int64>(bp_ * DR_HV_PK * 120.0);
    g_hv_fc = -1; g_hv_pop = false; g_dr_spent = false;
}

float64 dr_catch(Me& m, V3 pb, V3 vb, Ctl& c) {
    V3 n = vnorm(vsub(m.p, pb));
    V3 h = vflat(vsub(pb, m.p)); V3 hv = vflat(vsub(m.v, vb));
    V3 want = vmul(h, gv("dr_catch_k")); if (vlen(want) > 600.0) want = vmul(vnorm(want), 600.0);
    V3 e = vsub(want, hv);
    float64 el = vlen(e);
    V3 tu = n;
    if (n.z < -0.3) {
        float64 wgt = min(1.0, vlen(h) / 150.0);
        tu = vnorm(vadd(vmul(n, 1.0 - wgt), vmul(v3(0.0, 0.0, -1.0), wgt)));
    }
    V3 tf = vsub(m.f, vmul(tu, vdot(m.f, tu)));
    if (el > 60.0) { V3 eh = vsub(e, vmul(tu, vdot(e, tu))); if (vlen(eh) > 30.0) tf = eh; }
    c.th = 0.0; c.jump = false; c.hb = false;
    orient(m, tf, tu, 2.4, c);
    c.boost = el > 60.0 && vdot(m.u, tu) > 0.8 && vdot(m.f, vmul(e, 1.0 / max(el, 1.0))) > 0.6;
    if (c.boost) g_dr_boostf++;
    g_dr_close = -vdot(vsub(m.v, vb), n);
    return el;
}

int64 dr_tick(Me& m, int64 now, Ctl& c) {
    V3 pb = v3(0.0, 0.0, 0.0); V3 vb = pb;
    if (!dr_ball(pb, vb)) { bot_state_set("double reset: no ball"); return -1; }
    int64 f = phys_frame();
    if (now - g_dr_last > 600) { g_dr_state = DR_IDLE; g_dr_burn = false; }
    g_dr_last = now;
    float64 d = vlen(vsub(m.p, pb));
    bool used = m.jumped || m.dj;
    bool on_ball = d < 150.0 && vdot(m.u, vnorm(vsub(m.p, pb))) > 0.85 && m.p.z > 160.0;
    bool reset = g_dr_pused && !used && (on_ball || (dr_clear(m) && d < 230.0)) &&
                 (g_dr_state != DR_R2 || (g_dr_spent && g_dr_spent_clear && f - g_dr_spent_f >= 30));
    g_dr_pused = used;
    int64 in_state = now - g_dr_t;

    if (g_dr_state == DR_IDLE) {
        if (!m.ground && !dr_clear(m)) { recover_orient(m, gv("rc_gain"), c); bot_state_set("double reset: waiting to land"); return -1; }
        g_dr_tries++; g_dr_t0 = now; g_dr_boostf = 0; g_dr_backup = false; g_dr_v1 = 0.0; g_dr_v2 = 0.0; g_dr_resets = 0;
        ab_reset();
        dr_go(m.ground ? DR_SETUP : DR_R1, now, "");
        in_state = 0;
    }
    if (g_dr_state == DR_SETUP) {
        if (!m.ground && ab_phase == 3 && d < 2600.0) { dr_go(DR_R1, now, "airborne, docking"); in_state = 0; }
        else {
            if (in_state > 8000) { dr_go(DR_FAILED, now, "no reachable ball for 8 s"); return -1; }
            float64 sxw = m.p.x > 0.0 ? 1.0 : -1.0;
            bool on_wall = m.ground && abs(m.u.z) < 0.5 && abs(m.p.x) > 3700.0;
            if (g_dr_sub != 5) g_dr_left = false;
            if (g_dr_sub == 5) {
                c = ctl0(); c.jump = true; c.th = 0.0; c.boost = false;
                if (!m.ground) g_dr_left = true;
                if (f - g_dr_subf >= 14 && g_dr_left) { dr_go(DR_R1, now, "jumped off the wall, docking"); return -1; }
                if (f - g_dr_subf > 24) { g_dr_sub = 0; bot_state_set("double reset: wall jump didn't take, again"); return -1; }
                bot_state_set("double reset: jumping off the wall"); return -1;
            }
            if (on_wall && ab_phase <= 1) {
                float64 ball_off_wall = 4096.0 - abs(pb.x);
                bool above = pb.z > m.p.z + 150.0;
                V3 relb = vsub(pb, m.p);
                bool carrying = d < 280.0 && vdot(relb, m.f) > 60.0;
                if (carrying && m.p.z < 750.0 && vb.z > 450.0 && ball_off_wall < 170.0) {
                    drive_to(m, pb, gv("dr_carry_v"), true, c);
                    bot_state_set(std::format("double reset: carrying the ball up the wall  z {:.0f}", m.p.z));
                    ab_reset(); return -1;
                }
                bool flat_wall = abs(m.u.z) < 0.25 && m.p.z > 280.0;
                if (flat_wall && ((above && d < 650.0) || carrying)) { g_dr_sub = 5; g_dr_subf = f; c = ctl0(); c.jump = true; bot_state_set("double reset: jumping off the wall"); return -1; }
                V3 below = vsub(pb, v3(0.0, 0.0, 350.0));
                float64 vdes = max(0.0, vb.z + (below.z - m.p.z) * 2.0);
                drive_to(m, below, vdes, true, c);
                bt_set(pb, 0.0);
                bot_state_set(std::format("double reset: driving up the wall  d {:.0f}  ball {:.0f} off the wall", d, ball_off_wall));
                ab_reset();
                return -1;
            }
            if (m.ground && m.u.z > 0.5 && pb.z < 220.0 && abs(vb.z) < 200.0) {
                float64 sx = pb.x > 0.0 ? 1.0 : -1.0;
                float64 gy = enemy_goal(m.team).y > 0.0 ? 1.0 : -1.0;
                if (vb.x * sx > 350.0) {
                    float64 vbf = vlen(vflat(vb));
                    float64 vdes = min(2300.0, vbf + clamp((d - 260.0) * 1.2, 0.0, 1200.0));
                    drive_to(m, pb, vdes, true, c);
                    bot_state_set(std::format("double reset: ball rolling to the wall, chasing  d {:.0f}", d));
                } else {
                    V3 dir = vnorm(v3(sx, 0.35 * gy, 0.0));
                    V3 behind = vsub(pb, vmul(dir, 130.0));
                    float64 side = vdot(vsub(pb, m.p), dir);
                    if (side > 150.0 && vlen(vflat(vsub(behind, m.p))) < 1600.0) {
                        drive_to(m, behind, -1.0, true, c);
                        bot_state_set(std::format("double reset: pushing the ball into the wall  d {:.0f}", d));
                    } else {
                        drive_to(m, vsub(pb, vmul(dir, 700.0)), -1.0, true, c);
                        bot_state_set(std::format("double reset: coming round to push it into the wall  d {:.0f}", d));
                    }
                }
                bt_set(pb, 0.0); ab_reset(); return -1;
            }
            if (m.ground && ab_phase <= 1) {
                Pick k = pick_target(m, false, true, false, 1, now, 0.1);
                V3 hd = vnorm(vflat(vsub(pb, m.p)));
                float64 away = vdot(vflat(vb), hd) - vdot(vflat(m.v), hd);
                float64 sx = pb.x > 0.0 ? 1.0 : -1.0;
                bool wall_ball = abs(pb.x) > 3500.0 && m.u.z > 0.5;
                if (!k.ok || k.tau > gv("dr_takeoff_t") || away > 250.0 || wall_ball) {
                    float64 gd = vlen(vsub(pb, m.p));
                    drive_to(m, pb, (gd > 1400.0 || wall_ball) ? -1.0 : 700.0, true, c);
                    bt_set(pb, 0.0);
                    bot_state_set(std::format("double reset: setup, {}", away > 250.0 ? std::string("ball moving away, following") : wall_ball ? std::string("ball on the wall, driving up after it") : (k.ok ? std::format("touch {:.1f} s out, closing in", k.tau) : std::string("no touch yet"))));
                    ab_reset();
                    return -1;
                }
            }
            bot_state_set(std::format("double reset: setup (takeoff)  d {:.0f}", d));
            return 1;
        }
    }
    if (g_dr_state == DR_R1 || g_dr_state == DR_R2) {
        bool first = g_dr_state == DR_R1;
        if (reset) {
            g_dr_resets++;
            g_dr_close = vlen(vsub(m.v, vb));
            if (first) {
                g_dr_r1++; g_dr_v1 = g_dr_close; g_dr_r1_s = static_cast<float64>(now) / 1000.0;
                dr_go(DR_R1_OK, now, std::format("wheels touch at {:.0f} uu/s, z {:.0f}", g_dr_close, m.p.z));
            } else {
                g_dr_r2++; g_dr_v2 = g_dr_close; g_dr_gap_s = static_cast<float64>(now) / 1000.0 - g_dr_r1_s;
                dr_go(DR_R2_OK, now, std::format("wheels touch at {:.0f} uu/s, {:.2f} s after reset 1", g_dr_close, g_dr_gap_s));
            }
            in_state = 0;
        } else {
            std::string which = first ? "reset 1" : "reset 2";
            if (m.ground && m.p.z < 200.0) { dr_go(DR_FAILED, now, which + ": landed"); return -1; }
            bool at_surface = abs(m.p.x) > 3900.0 || abs(m.p.y) > 4950.0 || m.p.z > 1950.0;
            if (m.ground && at_surface && in_state > 150) { dr_go(DR_FAILED, now, which + ": back on a wall / the ceiling"); return -1; }
            if (pb.z < 180.0 && d > 300.0) { dr_go(DR_FAILED, now, which + ": ball dropped to the floor"); return -1; }
            if (in_state > 5000) { dr_go(DR_FAILED, now, which + ": no touch in 5 s"); return -1; }
            if (m.boost < 2.0) { dr_go(DR_FAILED, now, which + ": out of boost"); return -1; }
            if (first && S("dr_r1_plan")) {
                bot_state_set(std::format("double reset: reset 1 (flip-reset planner)  d {:.0f}  ball {:+.0f} above", d, pb.z - m.p.z));
                return 1;
            }
            if (first) {
                if (dr_get_under(m, pb, vb, c)) {
                    bot_state_set(std::format("double reset: reset 1, getting under the ball  d {:.0f}  ball {:+.0f} above", d, pb.z - m.p.z));
                    return -1;
                }
                dr_dock(m, pb, vb, gv("dr_soft"), true, c);
                bot_state_set(std::format("double reset: {}  d {:.0f}  closing {:.0f}  {}", dr_name(g_dr_state), d, g_dr_close, g_dr_burn ? "burn" : "posed"));
                return -1;
            }
            if (in_state > 3500) { dr_go(DR_FAILED, now, "reset 2: no second wheel contact within 3.5 s"); return -1; }
            std::string what = "";
            if (!g_dr_spent) {
                float64 rel_up = vb.z - m.v.z;
                if (g_hv_fc < 0) {
                    float64 el = dr_catch(m, pb, vb, c);
                    bool clear = !m.ground && d > 106.0;
                    bool riding = m.ground || d <= 106.0;
                    if (riding) c.boost = false;
                    if (m.ground && in_state > 80) { g_hv_fc = f; g_hv_pop = true; if (S("dr_log")) println("[double reset] ball riding on the wheels: jump off it, then stall"); }
                    float64 gap = max(0.0, d - 100.0);
                    float64 vz_rel = vb.z + 15.0;
                    float64 c_pred = sqrt(vz_rel * vz_rel + 1300.0 * gap);
                    bool centred = el < gv("dr_stall_err");
                    if (g_hv_fc < 0 && clear && (el < 60.0 || (centred && c_pred > gv("dr_stall_close")) || in_state > static_cast<int64>(gv("dr_stall_t") * 1000.0))) {
                        g_hv_fc = f;
                        if (S("dr_log")) println(std::format("[double reset] stall at {:.2f} s: gap {:.0f}, ball vz {:+.0f}, predicted catch {:.0f} uu/s, drift err {:.0f}", static_cast<float64>(in_state) / 1000.0, gap, vb.z, c_pred, el));
                    }
                    what = std::format("killing the drift  err {:.0f}  catch {:.0f}", el, c_pred);
                }
                if (g_hv_fc >= 0) {
                    int64 kk = f - g_hv_fc;
                    if (kk < 2) { c.jump = false; c.boost = false; what = "release"; }
                    else if (g_hv_pop && kk < 6) {
                        c = ctl0(); c.jump = true; what = "jump off the ball";
                    } else if (g_hv_pop && kk < 8) { c = ctl0(); c.jump = false; what = "release"; }
                    else {
                        c = ctl0(); c.jump = true; c.ro = -1.0; c.dr = 1.0;
                        what = "stall";
                        if (m.dj) {
                            g_dr_spent = true; g_dr_spent_f = f; g_dr_spent_clear = !m.ground && d > 112.0;
                            if (S("dr_log")) println(std::format("[double reset] flip 1 spent with a stall {:.2f} s after reset 1, {:.0f} uu from the ball", static_cast<float64>(in_state) / 1000.0, d));
                        } else if (kk > (g_hv_pop ? 18 : 12)) { dr_go(DR_FAILED, now, g_hv_pop ? "reset 2: jump off the ball + stall not taken by the game" : "reset 2: stall not taken by the game"); return -1; }
                    }
                }
            } else {
                float64 el = dr_catch(m, pb, vb, c);
                what = std::format("catching under it  err {:.0f}  offset {:.0f}  closing {:.0f}", el, vlen(vflat(vsub(pb, m.p))), g_dr_close);
            }
            bot_state_set(std::format("double reset: reset 2 ({})  d {:.0f}  ball {:+.0f} above", what, d, pb.z - m.p.z));
            return -1;
            return -1;
        }
    }
    if (g_dr_state == DR_R1_OK || g_dr_state == DR_R2_OK) {
        c.th = 0.0; c.boost = false; c.jump = false;
        V3 n = vnorm(vsub(m.p, pb));
        orient(m, vsub(m.f, vmul(n, vdot(m.f, n))), n, 1.0, c);
        if (!m.ground && f - g_dr_f >= 2) {
            if (g_dr_state == DR_R2_OK) {
                g_dr_flick = ce_rand() * 100.0 < gv("dr_flick_pct");
                dr_go(DR_SHOT, now, g_dr_flick ? "flip 2: flick" : "flip 2 kept for the shot");
            }
            else {
                float64 t_left = dr_time_to(pb.z, vb.z, 300.0);
                V3 up_ball = vnorm(vsub(pb, m.p));
                if (t_left < gv("dr_need_t")) { g_dr_backup = true; g_dr_flick = false; dr_go(DR_SHOT, now, std::format("ball low in {:.1f} s, no time for reset 2: shooting with flip 1", t_left)); }
                else { g_hv_fc = -1; g_hv_pop = false; g_dr_spent = false; g_dr_spent_clear = false; dr_go(DR_R2, now, std::format("{:.1f} s before the ball gets low: stall, then back under it", t_left)); }
            }
            in_state = 0;
        } else if (in_state > 400) { dr_go(DR_FAILED, now, "stuck on the ball"); return -1; }
        if (g_dr_state != DR_SHOT) { g_dr_flip_neutral = false; bot_state_set(std::format("double reset: {}", dr_name(g_dr_state))); return -1; }
    }
    if (g_dr_state == DR_SHOT && g_dr_flick) {
        int64 k = f - g_dr_f;
        V3 gd = vnorm(vsub(enemy_goal(m.team), pb));
        float64 fx = vdot(gd, m.f); float64 ry = vdot(gd, m.r);
        float64 nn = max(1e-6, sqrt(fx * fx + ry * ry));
        fx = fx / nn; ry = ry / nn;
        c.th = 0.0; c.boost = false; c.ro = 0.0;
        int64 w = static_cast<int64>(gv("dr_flick_wait"));
        if (k < w) { c.jump = false; V3 n = vnorm(vsub(m.p, pb)); orient(m, vsub(m.f, vmul(n, vdot(m.f, n))), n, 1.0, c); }
        else if (k < w + 7) { c.jump = true; c.pi = -fx; c.ya = ry; c.df = fx; c.dr = ry; if (!g_dr_shot_dodged) { g_dr_shot_dodged = true; g_dr_shots++; g_dr_flicks++; } }
        else { c.jump = false; c.pi = -fx; c.ya = ry; c.df = 0.0; c.dr = 0.0; }
        if (in_state > 700) { dr_go(DR_RECOVER, now, std::format("flicked after {} reset{}, ball {:.0f} uu/s", g_dr_resets, g_dr_resets == 1 ? "" : "s", vlen(vb))); return -1; }
        bot_state_set(std::format("double reset: flick ({:+.2f}, {:+.2f})", fx, ry));
        return -1;
    }
    if (g_dr_state == DR_SHOT) {
        if (!g_dr_shot_go) { ab_reset(); g_dr_shot_go = true; }
        if (ab_phase == 4 && !g_dr_shot_dodged) { g_dr_shot_dodged = true; g_dr_shots++; }
        if (g_dr_shot_dodged && ab_phase != 4) {
            dr_go(DR_RECOVER, now, std::format("shot with flip {} after {} reset{}, {:.1f} s from the start, boost used {:.0f}", g_dr_backup ? 1 : 2,
                g_dr_resets, g_dr_resets == 1 ? "" : "s", static_cast<float64>(now - g_dr_t0) / 1000.0, static_cast<float64>(g_dr_boostf) / 120.0 * BOOST_PER_S));
        } else if (in_state > 2500) dr_go(DR_RECOVER, now, "shot: no touch reachable in 2.5 s");
        else if (m.ground && m.p.z < 200.0) dr_go(DR_RECOVER, now, "shot: landed before the touch");
        else return 0;
    }
    if (g_dr_state == DR_RECOVER || g_dr_state == DR_FAILED) {
        if (m.ground && now - g_dr_t > 300) g_dr_state = DR_IDLE;
        recover_orient(m, gv("rc_gain"), c);
        c.th = 1.0; c.boost = false; c.jump = false;
        bot_state_set(std::format("double reset: {} ({})", g_dr_state == DR_FAILED ? "failed" : "done", g_dr_why));
        return -1;
    }
    return -1;
}

const int64 BZ_IDLE = 0; const int64 BZ_DRIB = 1; const int64 BZ_SHIFT = 2; const int64 BZ_AIR = 3; const int64 BZ_DONE = 4;
int64 g_bz_state = 0; int64 g_bz_f = 0; int64 g_bz_last = 0; std::string g_bz_why = "";
int64 g_bz_tries = 0; int64 g_bz_flicks = 0; float64 g_bz_sp0 = 0.0; float64 g_bz_best = 0.0; std::string g_bz_result = "";
float64 g_bz_side = 1.0;
int64 g_bz_retry = 0; float64 g_bz_R = 0.8; float64 g_bz_stick = 30.0; int64 g_bz_kd = -1; float64 g_bz_rmax = 0.0; V3 g_bz_vb0; bool g_bz_hit = false; float64 g_bz_swept = 0.0; float64 g_bz_dfx = -1.0; float64 g_bz_dfy = 0.0; float64 g_bz_rest = 999.0;
std::string bz_name(int64 s) {
    if (s == BZ_DRIB) return "dribble";
    if (s == BZ_SHIFT) return "ball to the hood";
    if (s == BZ_AIR) return "breezi";
    if (s == BZ_DONE) return "done";
    return "idle";
}
void bz_go(int64 s, std::string why) {
    if (S("dr_log")) println(std::format("[breezi] {} -> {}{}", bz_name(g_bz_state), bz_name(s), why.size() > 0 ? ": " + why : std::string("")));
    g_bz_state = s; g_bz_f = phys_frame(); g_bz_why = why;
}
bool bz_on_roof(Me& m, V3 pb, V3 vb) {
    V3 rel = vsub(pb, m.p);
    float64 up = vdot(rel, m.u);
    float64 fl = vlen(vsub(rel, vmul(m.u, up)));
    return m.ground && m.u.z > 0.85 && up > 110.0 && up < 190.0 && fl < 95.0 && vlen(vsub(vb, m.v)) < 350.0;
}
void bz_dribble(Me& m, V3 pb, V3 vb, float64 set, V3 gdir, Ctl& c) {
    V3 rel = vsub(pb, m.p);
    float64 ox = vdot(rel, m.f); float64 oy = vdot(rel, m.r);
    float64 vt = min(vdot(vb, m.f) + gv("bz_kx") * (ox - set), gv("bz_vmax"));
    float64 err = vt - vdot(m.v, m.f);
    c.th = clamp(err / 120.0, -1.0, 1.0);
    c.boost = err > 250.0;
    float64 hd = atan2(vdot(gdir, m.r), vdot(gdir, m.f));
    float64 rr = vdot(m.w, vcross(m.f, m.r));
    float64 rmax = gv("bz_rmax");
    float64 want = clamp(gv("bz_kh") * hd, -rmax, rmax);
    float64 oy_set = gv("bz_inside") * want / max(rmax, 0.001);
    want = want * max(0.0, 1.0 - abs(oy - oy_set) / 40.0);
    c.st = clamp(gv("bz_ky") * (oy - oy_set) + gv("bz_kr") * (want - rr), -1.0, 1.0);
    c.jump = false; c.hb = false;
}
float64 bz_threat(Me& m, V3 pb) {
    if (!valid_ptr(g_ge)) return 99.0;
    uint64 ca = g_g.ru64(g_ge + GE_CARS);
    int32 cn = g_g.r32(g_ge + GE_CARS + 8);
    if (cn < 0 || cn > 16) return 99.0;
    float64 best = 99.0;
    for (int64 i = 0; i < cn; i++) {
        uint64 o = g_g.ru64(ca + static_cast<uint64>(i) * 8);
        if (!valid_ptr(o) || o == g_car) continue;
        if (car_team(o) == m.team) continue;
        RBS r = g_g.__rvm<RBS>(o + RB_STATE);
        if (!is_finite(r.px) || abs(r.pz) > 2100.0 || r.pz < -50.0) continue;
        V3 ep = v3(r.px, r.py, r.pz); V3 ev = v3(r.vx, r.vy, r.vz);
        V3 to = vsub(pb, ep); float64 dist = vlen(to);
        float64 closing = max(vdot(ev, vmul(to, 1.0 / max(dist, 1.0))), 0.0);
        float64 t = dist / max(closing + 600.0, 1400.0);
        if (t < best) best = t;
    }
    return best;
}
bool bz_tick(Me& m, int64 now, Ctl& c) {
    V3 pb = v3(0.0, 0.0, 0.0); V3 vb = pb;
    if (!dr_ball(pb, vb)) { bot_state_set("breezi: no ball"); return false; }
    int64 f = phys_frame();
    if (now - g_bz_last > 600) g_bz_state = BZ_IDLE;
    g_bz_last = now;
    int64 k = f - g_bz_f;
    V3 goal = enemy_goal(m.team);
    V3 gdir = vnorm(vflat(vsub(goal, pb)));
    c = ctl0();
    if (g_bz_state == BZ_IDLE) {
        if (!bz_on_roof(m, pb, vb)) { bot_state_set("breezi: waiting for the ball on the roof"); return false; }
        g_bz_tries++; g_bz_retry = 0; g_bz_rest = 999.0; bz_go(BZ_DRIB, "ball on the roof"); k = 0;
    }
    if (g_bz_state == BZ_DRIB || g_bz_state == BZ_SHIFT) {
        if (!bz_on_roof(m, pb, vb)) { bz_go(BZ_DONE, "lost the ball off the roof"); g_bz_result = g_bz_why; return false; }
        bool shift = g_bz_state == BZ_SHIFT;
        bz_dribble(m, pb, vb, shift ? gv("bz_set_flick") : gv("bz_set"), gdir, c);
        float64 hd = abs(atan2(vdot(gdir, m.r), vdot(gdir, m.f)));
        if (!shift) {
            bool aimed = hd < gv("bz_aim_tol") / 57.3 && k > static_cast<int64>(gv("bz_drib_t") * 120.0);
            if (aimed) bz_go(BZ_SHIFT, std::format("aimed {:.0f} deg off their goal", hd * 57.3));
            else if (k > 360 || (k > 60 && hd > gv("bz_aim_max") / 57.3)) { bz_go(BZ_DONE, std::format("dribble not lined up ({:.0f} deg off), no breezi", hd * 57.3)); g_bz_result = g_bz_why; return false; }
            bot_state_set(std::format("breezi: dribbling, aiming ({:.0f} deg off)", hd * 57.3));
        } else {
            V3 relc = vsub(pb, m.p);
            float64 bfx = vdot(relc, m.f); float64 bfy = vdot(relc, m.r);
            float64 brv = vlen(vsub(vb, m.v));
            bool set_ok = bfx > 15.0 && bfx < 48.0 && abs(bfy) < 15.0 && brv < 140.0;
            if (k >= static_cast<int64>(gv("bz_shift_t") * 120.0) && !set_ok) {
                g_bz_retry++;
                if (g_bz_retry > 3) { bz_go(BZ_DONE, std::format("ball never set on the hood (fwd {:+.0f} side {:+.0f} rel {:.0f}), no breezi", bfx, bfy, brv)); g_bz_result = g_bz_why; return false; }
                bz_go(BZ_DRIB, std::format("setup not clean (ball fwd {:+.0f} side {:+.0f} rel {:.0f} uu/s), re-settling, try {}", bfx, bfy, brv, g_bz_retry));
                return true;
            }
            float64 upz = vdot(relc, m.u);
            float64 vrel_u = vdot(vsub(vb, m.v), m.u);
            if (upz < g_bz_rest) g_bz_rest = upz;
            bool seated = upz <= g_bz_rest + gv("bz_seat_dz") && abs(vrel_u) < gv("bz_seat_vz");
            bool waited = k >= static_cast<int64>((gv("bz_shift_t") + gv("bz_seat_wait")) * 120.0);
            float64 hd_now = abs(atan2(vdot(gdir, m.r), vdot(gdir, m.f))) * 57.3;
            bool aimed_now = hd_now < gv("bz_aim_tol");
            if (k >= static_cast<int64>(gv("bz_shift_t") * 120.0) && (!seated || !aimed_now) && !waited) { bot_state_set(aimed_now ? "breezi: waiting for the ball to sit on the roof" : "breezi: lining up again"); return true; }
            if (k >= static_cast<int64>(gv("bz_shift_t") * 120.0) && !aimed_now) {
                g_bz_retry++;
                if (g_bz_retry > 3) { bz_go(BZ_DONE, std::format("could not line up ({:.0f} deg off at the jump), no breezi", hd_now)); g_bz_result = g_bz_why; return false; }
                bz_go(BZ_DRIB, std::format("heading drifted {:.0f} deg off their goal before the jump, re-aiming (try {})", hd_now, g_bz_retry));
                return true;
            }
            if (k >= static_cast<int64>(gv("bz_shift_t") * 120.0)) {
                g_bz_sp0 = vlen(vflat(vb));
                if (S("dr_log")) println(std::format("[breezi] jump with the ball {} ({:.1f} uu over its rest, {:+.0f} uu/s vertical)", seated ? "seated" : "NOT seated (waited)", upz - g_bz_rest, vrel_u));
                g_bz_kd = -1; g_bz_hit = false;
                int64 sd = static_cast<int64>(gv("bz_side"));
                g_bz_side = sd == 1 ? 1.0 : (sd == 2 ? -1.0 : (ce_rand() < 0.5 ? 1.0 : -1.0));
                V3 rel = vsub(pb, m.p);
                bz_go(BZ_AIR, std::format("ball {:+.0f} uu along the roof, {:.0f} uu/s", vdot(rel, m.f), g_bz_sp0));
                k = 0;
            } else bot_state_set("breezi: ball to the front of the roof");
        }
        if (g_bz_state != BZ_AIR) return true;
    }
    if (g_bz_state == BZ_AIR && gv("bz_style") < 0.5) {
        int64 kj = static_cast<int64>(gv("bz_jump") * 120.0);
        int64 kmax = static_cast<int64>(gv("bz_top_tmax") * 120.0);
        float64 sd = g_bz_side;
        float64 dball = vlen(vsub(pb, m.p));
        if (g_bz_kd < 0) {
            if (k <= 1) g_bz_swept = 0.0;
            g_bz_swept += m.w.z * sd / 120.0;
            if (k < kj) c.jump = true;
            if (k >= 3) {
                float64 nose_down = asin(clamp(-m.f.z, -1.0, 1.0)) * 57.2958;
                float64 w_tilt = (nose_down - gv("bz_top_tilt")) / 57.2958 * 4.0;
                V3 wt = vsub(v3(0.0, 0.0, sd * 5.5), vmul(m.r, w_tilt));
                V3 e = vsub(wt, m.w);
                float64 kw = 3.0;
                c.ro = clamp(kw * vdot(e, m.f) * gv("sg_roll") / 6.0, -1.0, 1.0);
                c.pi = clamp(kw * vdot(e, m.r) * gv("sg_pitch") / 4.0, -1.0, 1.0);
                c.ya = clamp(kw * vdot(e, m.u) * gv("sg_yaw") / 3.0, -1.0, 1.0);
            }
            bot_state_set(std::format("breezi: TOP SPIN {:.0f} deg", g_bz_swept * 57.2958));
            g_bz_vb0 = vb;
            V3 tbz = vsub(pb, m.p);
            float64 elev = asin(clamp(vdot(tbz, m.u) / max(dball, 1.0), -1.0, 1.0)) * 57.2958;
            bool geo = g_bz_swept * 57.2958 >= gv("bz_top_minsweep") && elev >= gv("bz_top_elo") && elev <= gv("bz_top_ehi") && dball < gv("bz_top_reach");
            if ((k > kj + 2 && geo) || k >= static_cast<int64>(gv("bz_top_tmax") * 120.0)) {
                if (dball > gv("bz_top_abort")) {
                    bz_go(BZ_DONE, std::format("lost it in the spin (ball {:.0f} uu away), recovering", dball));
                    g_bz_result = g_bz_why; return true;
                }
                g_bz_kd = k + 1;
                c.jump = false;
                float64 lf = vdot(tbz, m.f); float64 lr = vdot(tbz, m.r);
                float64 ln = max(sqrt(lf * lf + lr * lr), 1.0);
                g_bz_dfx = lf / ln; g_bz_dfy = lr / ln;
                if (S("dr_log")) println(std::format("[breezi] top spin {:.0f} deg in {:.2f} s, ball {:.0f} uu away: musty", g_bz_swept * 57.2958, static_cast<float64>(k) / 120.0, dball));
            }
        } else {
            int64 j = k - g_bz_kd;
            if (j < 3) {
                c.jump = true; c.df = g_bz_dfx; c.dr = g_bz_dfy; c.pi = -g_bz_dfx; c.ya = g_bz_dfy; c.ro = 0.0;
                bot_state_set("breezi: MUSTY");
            } else if (j < 60) {
                if (!g_bz_hit && vlen(vsub(vb, g_bz_vb0)) > 250.0) {
                    g_bz_hit = true;
                    if (S("dr_log")) println(std::format("[breezi] BALL_CONTACT {:.2f} s after the jump, ball {:.0f} uu/s", static_cast<float64>(k) / 120.0, vlen(vflat(vb))));
                }
                bot_state_set(g_bz_hit ? "breezi: BALL_CONTACT" : "breezi: MUSTY");
            } else {
                float64 sp = vlen(vflat(vb));
                float64 ang = acos(clamp(vdot(vnorm(vflat(vb)), gdir), -1.0, 1.0)) * 57.3;
                g_bz_flicks++;
                if (sp - g_bz_sp0 > g_bz_best) g_bz_best = sp - g_bz_sp0;
                bz_go(BZ_DONE, std::format("ball {:.0f} -> {:.0f} uu/s, {:.0f} deg off their goal{}", g_bz_sp0, sp, ang, g_bz_hit ? "" : " (no clean contact)"));
                g_bz_result = g_bz_why;
                return false;
            }
        }
        if (m.ground && k > kj + 10 && g_bz_kd < 0) { bz_go(BZ_DONE, "landed before the musty"); g_bz_result = g_bz_why; return false; }
        return true;
    }
    if (g_bz_state == BZ_AIR && abs(gv("bz_style") - 3.0) < 0.5) {
        int64 kj = static_cast<int64>(gv("bz_jump") * 120.0);
        int64 kf = static_cast<int64>(gv("bz_tor_t") * 120.0);
        float64 sd = g_bz_side;
        float64 phi = gv("bz_tor_stick") / 57.29578;
        float64 dball = vlen(vsub(pb, m.p));
        if (k < kf - 3) {
            if (k < kj) c.jump = true;
            if (k >= 4) { c.ro = sd; c.ya = sd * gv("bz_tor_yaw"); c.pi = gv("bz_tor_drag"); }
            bot_state_set(k < kj ? "breezi: JUMP + TORNADO" : "breezi: TORNADO");
            g_bz_vb0 = vb;
        } else if (k < kf - 1) {
            c.ro = sd; c.ya = sd * gv("bz_tor_yaw"); c.pi = gv("bz_tor_drag");
            if (dball > gv("bz_tor_reach")) {
                bz_go(BZ_DONE, std::format("lost it in the tornado (ball {:.0f} uu away), recovering", dball));
                g_bz_result = g_bz_why; return true;
            }
            bot_state_set("breezi: DODGE_PREP");
            g_bz_vb0 = vb;
        } else if (k == kf - 1) {
            c.jump = false;
        } else if (k < kf + 3) {
            c.jump = true; c.df = cos(phi); c.dr = sd * sin(phi); c.pi = -cos(phi); c.ya = sd * sin(phi); c.ro = 0.0;
            bot_state_set("breezi: FLICK");
        } else if (k < kf + 60) {
            if (!g_bz_hit && vlen(vsub(vb, g_bz_vb0)) > 250.0) {
                g_bz_hit = true;
                if (S("dr_log")) println(std::format("[breezi] BALL_CONTACT {:.2f} s after the jump, ball {:.0f} uu/s", static_cast<float64>(k) / 120.0, vlen(vflat(vb))));
            }
            bot_state_set(g_bz_hit ? "breezi: BALL_CONTACT" : "breezi: FLICK");
        } else {
            float64 sp = vlen(vflat(vb));
            float64 ang = acos(clamp(vdot(vnorm(vflat(vb)), gdir), -1.0, 1.0)) * 57.3;
            g_bz_flicks++;
            if (sp - g_bz_sp0 > g_bz_best) g_bz_best = sp - g_bz_sp0;
            bz_go(BZ_DONE, std::format("ball {:.0f} -> {:.0f} uu/s, {:.0f} deg off their goal{}", g_bz_sp0, sp, ang, g_bz_hit ? "" : " (no clean contact)"));
            g_bz_result = g_bz_why;
            return false;
        }
        if (m.ground && k > kj + 10 && k < kf) { bz_go(BZ_DONE, "landed before the flick"); g_bz_result = g_bz_why; return false; }
        return true;
    }
    if (g_bz_state == BZ_AIR && gv("bz_style") > 1.5) {
        int64 kj = static_cast<int64>(gv("bz_jump") * 120.0);
        int64 ks0 = 3;
        int64 ks1 = ks0 + static_cast<int64>(gv("bz_spin_t") * 120.0);
        int64 kn0 = max(ks1, static_cast<int64>(0.25 * 120.0));
        int64 kf = kn0 + static_cast<int64>(gv("bz_nose_t") * 120.0);
        float64 sd = g_bz_side;
        V3 tb = vsub(pb, m.p);
        float64 dball = vlen(tb);
        float64 lu = vdot(tb, m.u);
        if (k < kf - 2) {
            if (k < kj) c.jump = true;
            if (k >= ks0 && k < ks1) c.ro = sd * gv("bz_spin_r");
            if (k >= kn0) c.pi = -1.0;
            bot_state_set(k < ks1 ? "breezi: JUMP + SPIN" : "breezi: MUSTY_SETUP");
            g_bz_vb0 = vb;
        } else if (k < kf) {
            c.pi = -1.0;
            if (dball > gv("bz_reach") + 40.0) {
                bz_go(BZ_DONE, std::format("lost it before the musty (ball {:.0f} uu away), recovering", dball));
                g_bz_result = g_bz_why; return true;
            }
            bot_state_set("breezi: DODGE_PREP");
            g_bz_vb0 = vb;
        } else if (k == kf) {
            c.jump = false;
            bot_state_set("breezi: DODGE_PREP");
        } else if (k < kf + 4) {
            c.jump = true; c.df = -1.0; c.dr = 0.0; c.pi = 1.0; c.ya = 0.0; c.ro = 0.0;
            bot_state_set("breezi: BACKFLIP");
        } else if (k < kf + 60) {
            if (!g_bz_hit && vlen(vsub(vb, g_bz_vb0)) > 250.0) {
                g_bz_hit = true;
                if (S("dr_log")) println(std::format("[breezi] BALL_CONTACT {:.2f} s after the jump, ball {:.0f} uu/s", static_cast<float64>(k) / 120.0, vlen(vflat(vb))));
            }
            bot_state_set(g_bz_hit ? "breezi: BALL_CONTACT" : "breezi: BACKFLIP");
        } else {
            float64 sp = vlen(vflat(vb));
            float64 ang = acos(clamp(vdot(vnorm(vflat(vb)), gdir), -1.0, 1.0)) * 57.3;
            g_bz_flicks++;
            if (sp - g_bz_sp0 > g_bz_best) g_bz_best = sp - g_bz_sp0;
            bz_go(BZ_DONE, std::format("ball {:.0f} -> {:.0f} uu/s, {:.0f} deg off their goal{}", g_bz_sp0, sp, ang, g_bz_hit ? "" : " (no clean contact)"));
            g_bz_result = g_bz_why;
            return false;
        }
        if (m.ground && k > kj + 10 && k < kf) { bz_go(BZ_DONE, "landed before the musty"); g_bz_result = g_bz_why; return false; }
        return true;
    }
    if (g_bz_state == BZ_AIR) {
        int64 kj = static_cast<int64>(gv("bz_jump") * 120.0);
        int64 kr = static_cast<int64>(gv("bz_roll_t0") * 120.0);
        int64 kT = static_cast<int64>(gv("bz_flip_t") * 120.0);
        float64 sd = g_bz_side;
        float64 phi = sd * gv("bz_stick") / 57.29578;
        V3 tb = vsub(pb, m.p);
        float64 dball = vlen(tb);
        float64 lu = vdot(tb, m.u);
        if (k < kj) {
            c.jump = true;
            if (k >= kr) c.ro = sd * gv("bz_tilt");
            bot_state_set("breezi: JUMP");
            g_bz_vb0 = vb;
        } else if (k < kT - 2) {
            c.ro = sd * gv("bz_tilt");
            bot_state_set("breezi: AIR_ROLL");
            g_bz_vb0 = vb;
        } else if (k < kT) {
            c.ro = sd * gv("bz_tilt");
            if (dball > gv("bz_reach") || lu < -20.0) {
                bz_go(BZ_DONE, std::format("lost it before the dodge (ball {:.0f} uu away, {:+.0f} over the roof), recovering", dball, lu));
                g_bz_result = g_bz_why; return true;
            }
            bot_state_set("breezi: DODGE_PREP");
            g_bz_vb0 = vb;
        } else if (k == kT) {
            c.jump = false; c.ro = -sd * gv("bz_thru");
            bot_state_set("breezi: DODGE_PREP");
        } else if (k < kT + 4) {
            c.jump = true; c.df = cos(phi); c.dr = sin(phi); c.pi = -cos(phi); c.ya = sin(phi);
            c.ro = -sd * gv("bz_thru");
            bot_state_set("breezi: DODGE_EXECUTION");
        } else if (k < kT + 60) {
            c.ro = -sd * gv("bz_thru");
            if (!g_bz_hit && vlen(vsub(vb, g_bz_vb0)) > 250.0) {
                g_bz_hit = true;
                if (S("dr_log")) println(std::format("[breezi] BALL_CONTACT {:.2f} s after the jump, ball {:.0f} uu/s", static_cast<float64>(k) / 120.0, vlen(vflat(vb))));
            }
            if (g_bz_hit) c.ro = 0.0;
            bot_state_set(g_bz_hit ? "breezi: BALL_CONTACT" : "breezi: corkscrew");
        } else {
            float64 sp = vlen(vflat(vb));
            float64 ang = acos(clamp(vdot(vnorm(vflat(vb)), gdir), -1.0, 1.0)) * 57.3;
            g_bz_flicks++;
            if (sp - g_bz_sp0 > g_bz_best) g_bz_best = sp - g_bz_sp0;
            bz_go(BZ_DONE, std::format("ball {:.0f} -> {:.0f} uu/s, {:.0f} deg off their goal{}", g_bz_sp0, sp, ang, g_bz_hit ? "" : " (no clean contact)"));
            g_bz_result = g_bz_why;
            return false;
        }
        if (m.ground && k > kj + 10 && k < kT) { bz_go(BZ_DONE, "landed before the dodge"); g_bz_result = g_bz_why; return false; }
        return true;
    }
    if (g_bz_state == BZ_DONE) {
        recover_orient(m, gv("rc_gain"), c); c.th = 1.0;
        bot_state_set("breezi: " + g_bz_why);
        return !m.ground;
    }
    return false;
}

void aerial_tick(Me& m, int64 kind, int64 now, Ctl& c) {
    c = ctl_user();
    bool to_goal = S("ab_goal");
    int64 mode = kind == 2 ? 2 : static_cast<int64>(gv("ab_mode"));
    if (!bot_predict(now)) { bot_state_set("no ball"); return; }
    if (mode == 4) {
        if (!bz_tick(m, now, c) && g_bz_state != BZ_DONE) { c = ctl_user(); }
        return;
    }
    if (mode == 3) {
        int64 want = dr_tick(m, now, c);
        if (want < 0) return;
        mode = want;
        if (g_dr_state == DR_SHOT) to_goal = true;
    }

    if (ab_phase == 0 || (ab_phase == 1 && now - ab_select_t > 100)) {
        Pick k = pick_target(m, kind == 1, true, to_goal, mode, now, 0.1);
        ab_select_t = now;
        if (k.ok) {
            ab_air = k.air;
            ab_t_hit = now + static_cast<int64>(k.tau * 1000.0);
            ab_bad_t = 0;
            if (k.air && m.ground) { ab_phase = 2; ab_jump_t = now; }
            else if (k.air) ab_phase = 3;
            else ab_phase = 1;
        } else {
            ab_phase = 1;
            ab_t_hit = 0;
        }
    }

    float64 tau = static_cast<float64>(ab_t_hit - now) / 1000.0;
    V3 B = bp_at(bp_index(ab_t_hit));
    V3 a = aim_dir(m, B, to_goal);
    V3 T = contact_point(m, B, mode, to_goal);

    if (ab_phase == 1) {
        if (ab_t_hit == 0) {
            if (!m.ground) { recover_orient(m, gv("rc_gain"), c); bot_state_set("no touch reachable: recovering"); return; }
            if (!S("ab_drive")) { bot_state_set("waiting for a reachable ball"); return; }
            int64 li = 0;
            for (int64 i = 0; i < g_bpx.size(); i++) { if (g_bpz[i] < 200.0) { li = i; break; } }
            V3 L = bp_at(li);
            drive_to(m, v3(L.x, L.y, 17.0), -1.0, S("ab_autoboost"), c);
            bt_set(v3(L.x, L.y, 17.0), 0.0);
            bot_state_set("auto drive");
            return;
        }
        if (ab_air) { ab_phase = m.ground ? 2 : 3; ab_jump_t = now; }
        else {
            T = vsub(B, vmul(vnorm(vflat(a)), BALL_R + CAR_NOSE));
            T.z = 17.0;
            float64 dist = vlen(vflat(vsub(T, m.p)));
            float64 vdes = tau > 0.05 ? dist / tau : -1.0;
            drive_to(m, T, vdes > 2250.0 ? -1.0 : vdes, true, c);
            bt_set(T, tau);
            bot_state_set(std::format("strike  {:.2f}s", tau));
            if (S("st_dodge") && tau < 0.24 && dist < BALL_R + 450.0 && m.ground) start_dodge(m, now);
            if (tau < -0.3) ab_reset();
            return;
        }
    }

    if (ab_phase == 2) {
        int64 dt = now - ab_jump_t;
        V3 g = v3(0.0, 0.0, GRAV);
        V3 delta = vsub(vsub(vsub(T, m.p), vmul(m.v, tau)), vmul(g, 0.5 * tau * tau));
        orient(m, delta, v3(0.0, 0.0, 1.0), 1.0, c);
        c.th = 1.0;
        c.boost = dt > 50 && vdot(m.f, vnorm(delta)) > 0.5;
        bool fast = S("ab_fast");
        if (dt < 200) c.jump = true;
        else if (fast && dt < 217) c.jump = false;
        else if (fast && dt < 250) { c.jump = true; c.pi = 0.0; c.ya = 0.0; c.ro = 0.0; }
        else { ab_phase = 3; }
        bot_state_set(fast ? "fast aerial takeoff" : "takeoff");
        bt_set(T, tau);
        return;
    }

    if (ab_phase == 3) {
        if (m.ground && now - ab_jump_t > 400) { ab_reset(); bot_state_set("landed"); return; }
        if (tau < -0.2) { ab_reset(); return; }
        V3 g = v3(0.0, 0.0, GRAV);
        float64 tt = max(tau, 0.03);
        V3 delta = vsub(vsub(vsub(T, m.p), vmul(m.v, tt)), vmul(g, 0.5 * tt * tt));
        float64 need = 2.0 * vlen(delta) / (tt * tt);
        if (need > BOOST_AIR * 1.05 && tau > 0.3) {
            if (ab_bad_t == 0) ab_bad_t = now;
            if (now - ab_bad_t > 150) {
                Pick k = pick_target(m, false, true, to_goal, mode, now, 0.2);
                ab_bad_t = 0;
                if (k.ok) { ab_t_hit = now + static_cast<int64>(k.tau * 1000.0); ab_fin = false; bot_state_set("re-plan"); return; }
            }
        } else ab_bad_t = 0;
        V3 dir = vnorm(delta);
        float64 dist_b = vlen(vsub(B, m.p));
        float64 dl = vlen(delta);
        if (dl < 80.0) ab_fin = true;
        if (dl > 150.0) ab_fin = false;
        bool fin = mode == 1 ? tau < RS_POSE : (ab_fin || tau < gv("ab_final") * 0.5);
        V3 tf = dir; V3 tu = m.u;
        if (fin) {
            if (mode == 0) tf = vnorm(vsub(B, m.p));
            else if (mode == 1) {
                int64 bi = bp_index(ab_t_hit);
                V3 vb = vmul(vsub(bp_at(bi + 1), bp_at(bi)), 1.0 / SIM_DT);
                V3 vr = vsub(vb, m.v);
                tu = vlen(vr) > 100.0 ? vnorm(vr) : vnorm(vsub(m.p, B));
                tf = vsub(m.f, vmul(tu, vdot(m.f, tu)));
                if (vlen(tf) < 0.2) tf = vsub(m.r, vmul(tu, vdot(m.r, tu)));
                float64 tt2 = max(tau, 0.02);
                V3 pp = vadd(vadd(m.p, vmul(m.v, tt2)), vmul(v3(0.0, 0.0, GRAV), 0.5 * tt2 * tt2));
                V3 err = vsub(vadd(B, vmul(tu, BALL_R + 22.0)), pp);
                err = vsub(err, vmul(tu, vdot(err, tu)));
                g_rs_err = vlen(err);
                if (g_rs_err > 12.0) tf = vnorm(err);
            }
            else { tf = vnorm(vsub(B, m.p)); }
        }
        bool drs = g_dr_state == DR_SHOT;
        orient(m, tf, tu, drs ? 2.2 : gv("ab_turn"), c);
        float64 face = vdot(m.f, dir);
        g_ab_face = face; g_ab_dlen = vlen(delta); g_ab_need = need;
        bool want = !fin && face > (drs ? 0.7 : 0.85) && need > 260.0;
        if (fin && mode == 0) want = vdot(m.f, dir) > 0.85 && dl > 60.0;
        if (fin && mode == 1) want = g_rs_err > 14.0 && tau > 0.06 && vdot(m.f, vnorm(vsub(tf, vmul(m.u, vdot(tf, m.u))))) > 0.93 && vdot(m.u, tu) > 0.9;
        if (mode == 2) want = face > 0.55 && dl > 35.0 && need > 90.0;
        if (S("ab_autoboost")) c.boost = want || user_boost();
        c.th = 1.0;
        c.jump = false;
        bool dr_shot = g_dr_state == DR_SHOT;
        if (mode == 0 && (S("ab_dodge") || dr_shot) && tau < 0.07 && dist_b < BALL_R + 170.0 && !m.dj && (now - ab_jump_t < 1150 || dr_shot)) start_dodge(m, now);
        bt_set(T, tau);
        bot_state_set(std::format("{}  {:.2f}s  need {:.0f}", fin ? "final" : "air", tau, need));
        return;
    }

    if (ab_phase == 4) {
        int64 dt = now - ab_dodge_t;
        V3 d = vnorm(vflat(vsub(B, m.p)));
        float64 side = clamp(vdot(d, m.r) * 1.5, -1.0, 1.0);
        int64 t_press = ab_dodge_ground ? 80 : 20;
        if (ab_dodge_ground && dt < 50) { c.jump = true; c.th = 1.0; c.boost = false; }
        else if (dt < t_press) { c.jump = false; }
        else if (dt < t_press + 60) { c.jump = true; c.pi = -1.0; c.ya = side; c.ro = 0.0; c.df = 1.0; c.dr = side; }
        else { c.jump = false; c.pi = -1.0; c.ya = side; }
        c.boost = false;
        bot_state_set("dodge");
        if (dt > 650) ab_phase = 5;
        return;
    }

    if (ab_phase == 5) {
        if (m.ground) { ab_reset(); return; }
        recover_orient(m, gv("rc_gain"), c);
        c.th = 1.0;
        bot_state_set("landing");
        return;
    }
}

int64 g_dd_until = 0; int64 g_dd_count = 0; int64 g_dd_last = 0;
bool dd_tick(Me& m, int64 now, Ctl& c) {
    if (now < g_dd_until) { c = ctl_user(); c.jump = true; return true; }
    if (!m.ground || m.u.z < 0.7 || now - g_dd_last < 900 || !valid_ptr(g_ge)) return false;
    uint64 ca = g_g.ru64(g_ge + GE_CARS);
    int32 cn = g_g.r32(g_ge + GE_CARS + 8);
    if (cn < 0 || cn > 16) return false;
    float64 lead = gv("dd_lead");
    for (int64 i = 0; i < cn; i++) {
        uint64 o = g_g.ru64(ca + static_cast<uint64>(i) * 8);
        if (!valid_ptr(o) || o == g_car || car_team(o) == m.team) continue;
        RBS r = g_g.__rvm<RBS>(o + RB_STATE);
        if (!is_finite(r.px) || abs(r.pz - m.p.z) > 120.0) continue;
        V3 ev = v3(r.vx, r.vy, r.vz);
        if (vlen(ev) < 2150.0) continue;
        V3 rp = vsub(v3(r.px, r.py, r.pz), m.p);
        V3 rv = vsub(ev, m.v);
        float64 rv2 = vdot(rv, rv);
        if (rv2 < 1.0) continue;
        float64 tca = -vdot(rp, rv) / rv2;
        if (tca < 0.04 || tca > lead) continue;
        V3 miss = vadd(rp, vmul(rv, tca));
        if (vlen(miss) > 125.0) continue;
        g_dd_until = now + 200; g_dd_last = now; g_dd_count++;
        c = ctl_user(); c.jump = true;
        return true;
    }
    return false;
}

std::string demo_tick(Me& m, int64 now, Ctl& c) {
    c = ctl_user();
    if (!valid_ptr(g_ge)) return "no match";
    uint64 ca = g_g.ru64(g_ge + GE_CARS);
    int32 cn = g_g.r32(g_ge + GE_CARS + 8);
    if (cn < 0 || cn > 16) return "no cars";
    float64 best = 1e18;
    V3 tp = m.p; V3 tv = m.v;
    bool found = false;
    for (int64 i = 0; i < cn; i++) {
        uint64 o = g_g.ru64(ca + static_cast<uint64>(i) * 8);
        if (!valid_ptr(o) || o == g_car) continue;
        if (car_team(o) == m.team && !S("dm_team")) continue;
        RBS r = g_g.__rvm<RBS>(o + RB_STATE);
        if (!is_finite(r.px) || abs(r.pz) > 2100.0 || r.pz < -50.0) continue;
        V3 ep = v3(r.px, r.py, r.pz);
        V3 d = vsub(ep, m.p);
        float64 dist = vlen(d);
        float64 score = dist * (1.6 - vdot(vnorm(d), m.f));
        if (score < best) { best = score; tp = ep; tv = v3(r.vx, r.vy, r.vz); found = true; }
    }
    if (!found) return "no enemy";
    V3 ap = tp;
    float64 sp = max(vdot(m.v, m.f), 0.0);
    for (int64 k = 0; k < 4; k++) {
        float64 t = vlen(vsub(ap, m.p)) / max(sp + 600.0, 1500.0);
        ap = vadd(tp, vmul(tv, min(t, 1.5)));
        if (ap.z < 17.0) ap.z = 17.0;
    }
    drive_to(m, ap, -1.0, true, c);
    V3 d = vsub(ap, m.p);
    c.boost = abs(atan2(vdot(d, m.r), vdot(d, m.f))) < 0.45;
    float64 dist = vlen(vsub(tp, m.p));
    if (tp.z > 130.0 && dist < 520.0 && m.ground) c.jump = true;
    bt_set(ap, 0.0);
    return std::format("demo  {:.0f} uu  {:.0f} km/h", dist, vlen(m.v) * 0.036);
}

bool g_duo_ready = false;
uint64 g_duo_mate_car = 0;
int64 g_duo_role = 0;
bool g_ce_duo = false;
uint64 g_ce_mate = 0;
int64 g_ce_hf_t = 0;
int32 g_ce_state_idx = -1;
bool g_ce_post_goal = false;
int64 g_ce_t0 = 0;
int64 g_ce_variant = 0;
float64 g_ce_dir = 1.0;
int64 g_ce_delay = 0;
bool g_ce_ours = true;
float64 g_ce_last_by = 0.0;
uint64 g_ce_rng = 0x9E3779B97F4A7C15;
V3 g_ce_spot;
int64 g_ce_run = 0;
int64 g_ce_trick = -1;
int64 g_ce_trick_t = 0;
float64 ce_rand() { g_ce_rng = g_ce_rng * 6364136223846793005 + 1442695040888963407; return static_cast<float64>((g_ce_rng >> 33) & 0xFFFFFF) / 16777216.0; }
bool celebrate_active(Me& m, int64 now) {
    if (!valid_ptr(g_ge)) { g_ce_post_goal = false; return false; }
    int32 idx = g_g.r32(g_ge + GE_STATE_NAME);
    bool post = false;
    if (idx == g_ce_state_idx) post = true;
    else if (idx > 0 && g_ce_state_idx < 0) {
        if (name_of(g_g.ru64(g_base + RVA_GNAMES), idx) == "PostGoalScored") { g_ce_state_idx = idx; post = true; }
    }
    if (!post) {
        uint64 ba = g_g.ru64(g_ge + GE_BALLS);
        if (valid_ptr(ba) && g_g.r32(g_ge + GE_BALLS + 8) > 0) { uint64 b = g_g.ru64(ba); if (valid_ptr(b)) { float64 y = g_g.rf32(b + RB_STATE + 0x14); if (abs(y) > 1.0) g_ce_last_by = y; } }
    }
    if (post && !g_ce_post_goal) {
        g_ce_t0 = now;
        g_ce_rng = g_ce_rng ^ static_cast<uint64>(now);
        g_ce_variant = static_cast<int64>(ce_rand() * 3.0);
        g_ce_dir = ce_rand() < 0.5 ? -1.0 : 1.0;
        g_ce_delay = 150 + static_cast<int64>(ce_rand() * 350.0);
        g_ce_ours = (enemy_goal(m.team).y > 0.0) == (g_ce_last_by > 0.0);
        g_ce_duo = g_ce_ours && S("duo_on") && S("duo_celebrate") && g_duo_ready && valid_ptr(g_duo_mate_car);
        g_ce_mate = g_duo_mate_car;
        g_ce_hf_t = 0;
        if (g_ce_duo) g_ce_delay = 120;
        float64 back = enemy_goal(m.team).y > 0.0 ? -1.0 : 1.0;
        g_ce_spot = v3(clamp(m.p.x + g_ce_dir * (1200.0 + ce_rand() * 2200.0), -3300.0, 3300.0), clamp(m.p.y + back * (900.0 + ce_rand() * 2600.0), -4300.0, 4300.0), 17.0);
        g_ce_run = 500 + static_cast<int64>(ce_rand() * 900.0);
        g_ce_trick = -1;
    }
    g_ce_post_goal = post;
    return post;
}
std::string duo_celebrate(Me& m, int64 now, float64 t, Ctl& c) {
    RBS s = g_g.__rvm<RBS>(g_ce_mate + RB_STATE);
    if (!is_finite(s.px) || abs(s.px) > 20000.0) { g_ce_duo = false; return "goal: duo lost"; }
    V3 mp = v3(s.px, s.py, s.pz);
    V3 mv = v3(s.vx, s.vy, s.vz);
    V3 d = vflat(vsub(mp, m.p));
    float64 dist = vlen(d);
    if (g_ce_hf_t == 0) {
        if (t > 2.85 || dist > 6000.0) g_ce_hf_t = -1;
        else {
            V3 vr = vflat(vsub(mv, m.v));
            float64 vv = vdot(vr, vr);
            float64 tstar = vv > 10000.0 ? -vdot(d, vr) / vv : 9.0;
            float64 miss = (tstar > 0.0 && tstar < 9.0) ? vlen(vadd(d, vmul(vr, tstar))) : 9999.0;
            if (m.ground && tstar > 0.0 && tstar < 0.30 && miss < 90.0) g_ce_hf_t = now;
            else { drive_to(m, mp, dist < 1800.0 ? 1300.0 : 2250.0, true, c); return "goal: duo, closing in for the high five"; }
        }
    }
    if (g_ce_hf_t > 0) {
        int64 u = now - g_ce_hf_t;
        if (u < 220) { c.jump = true; c.th = 1.0; return "goal: HIGH FIVE"; }
        if (u < 1500 && !m.ground) { c.th = 1.0; return "goal: HIGH FIVE"; }
        if (u > 400) g_ce_hf_t = -1;
        else return "goal: HIGH FIVE";
    }
    c.th = 1.0; c.st = g_duo_role == 0 ? 1.0 : -1.0; c.hb = true;
    c.boost = std::fmod(t, 0.9) < 0.3;
    return "goal: duo donuts";
}
std::string celebrate_tick(Me& m, int64 now, Ctl& c) {
    c = ctl0();
    float64 t = static_cast<float64>(now - g_ce_t0 - g_ce_delay) / 1000.0;
    if (t < 0.0) return "goal: reacting";
    if (!g_ce_ours) {
        if (g_ce_variant == 0 && t > 0.6 && t < 0.72) c.jump = true;
        c.st = 0.15 * g_ce_dir;
        return "goal against: coasting";
    }
    if (g_ce_duo) return duo_celebrate(m, now, t, c);
    if (g_ce_trick < 0 && t * 1000.0 < static_cast<float64>(g_ce_run) && vlen(vflat(vsub(g_ce_spot, m.p))) > 500.0) {
        if (!m.ground) { orient(m, vflat(m.v), v3(0.0, 0.0, 1.0), 1.0, c); c.th = 1.0; }
        else drive_to(m, g_ce_spot, -1.0, true, c);
        return "goal: driving off";
    }
    int64 u = g_ce_trick < 0 ? 0 : now - g_ce_trick_t;
    int64 len = g_ce_trick == 0 ? 900 : (g_ce_trick == 1 || g_ce_trick == 4 ? 1300 : (g_ce_trick == 5 ? 700 : 950));
    if (g_ce_trick < 0 || (u >= len && m.ground)) {
        int64 next = static_cast<int64>(ce_rand() * 6.0);
        if (next == g_ce_trick) next = (next + 1) % 6;
        g_ce_trick = next; g_ce_trick_t = now; u = 0;
        g_ce_dir = ce_rand() < 0.5 ? -1.0 : 1.0;
    }
    if (u >= len) { orient(m, vflat(m.v), v3(0.0, 0.0, 1.0), 1.2, c); c.th = 1.0; return "goal: landing"; }
    c.th = 1.0;
    if (g_ce_trick == 0) {
        c.st = g_ce_dir; c.hb = true; c.boost = u % 900 < 320;
        return "goal: donuts";
    }
    if (g_ce_trick == 1) {
        c.jump = u < 180 || (u > 260 && u < 340);
        if (!m.ground) c.ro = g_ce_dir;
        return "goal: spin";
    }
    if (g_ce_trick == 2) {
        c.jump = u < 60;
        if (u > 140 && u < 220) { c.jump = true; c.pi = -1.0; c.df = 1.0; }
        return "goal: front flip";
    }
    if (g_ce_trick == 3) {
        c.jump = u < 60;
        if (u > 140 && u < 220) { c.jump = true; c.ya = g_ce_dir; c.dr = g_ce_dir; }
        return "goal: side flip";
    }
    if (g_ce_trick == 4) {
        c.jump = u < 200;
        if (u > 90 && u < 330) c.pi = 1.0;
        if (u > 250 && u < 1000) { c.boost = true; c.ro = g_ce_dir; }
        return "goal: corkscrew";
    }
    c.st = u % 300 < 150 ? 1.0 : -1.0;
    c.hb = u % 150 < 60;
    return "goal: fishtail";
}

int64 sq_kind = 0;
int64 sq_t0 = 0;
int64 sq_t1 = 0;
V3 sq_f0;
float64 sq_dir = 1.0;
std::string seq_tick(Me& m, int64 now, Ctl& c) {
    c = ctl_user();
    int64 t = now - sq_t0;
    if (sq_kind == 1) {
        c.th = 1.0; c.boost = true;
        float64 s = sq_dir;
        if (sq_t1 == 0) {
            if (vdot(m.v, m.f) < gv("sf_speed") && m.ground && t < 2000) { c.st = -s * 0.12; return "speed flip: build speed"; }
            sq_t1 = now;
        }
        int64 u = now - sq_t1;
        if (u < 60) { c.jump = true; return "speed flip: jump"; }
        if (u < 85) { c.jump = false; return "speed flip: release"; }
        if (u < 140) { float64 dg = gv("sf_diag"); c.jump = true; c.pi = -1.0; c.ya = s * dg; c.df = 1.0; c.dr = s * dg; return "speed flip: dodge"; }
        if (u < 700 && !m.ground) {
            c.pi = 1.0; c.df = -1.0; c.dr = -s * gv("sf_cdr");
            c.ya = -s * gv("sf_yaw"); c.ro = s * gv("sf_rsign") * gv("sf_roll");
            if (u > 450) orient(m, vflat(m.v), v3(0.0, 0.0, 1.0), 1.0, c);
            return "speed flip: cancel";
        }
        sq_kind = 0;
        return "speed flip: done";
    }
    if (sq_kind == 2) {
        c.th = -1.0; c.boost = false;
        V3 back = vmul(vnorm(vflat(sq_f0)), -1.0);
        if (t < 60) { c.jump = true; return "half flip: jump"; }
        if (t < 90) { c.jump = false; return "half flip: release"; }
        if (t < 150) { c.jump = true; c.pi = 1.0; c.df = -1.0; return "half flip: back dodge"; }
        V3 f0r = vnorm(vflat(sq_f0));
        if (!m.ground && (t < 680 || (t < 950 && vdot(m.u, f0r) < 0.75))) {
            c.pi = -1.0; c.df = 1.0; c.th = 1.0;
            V3 f0 = vnorm(vflat(sq_f0));
            if (t > 150 && vdot(m.u, f0) < 0.75) c.ro = gb("hf_left") ? -1.0 : 1.0;
            return "half flip: cancel + roll";
        }
        if (t < 1500 && !m.ground) {
            orient(m, back, v3(0.0, 0.0, 1.0), 1.2, c);
            c.th = 1.0;
            c.boost = vdot(m.f, back) > 0.85;
            return "half flip: land";
        }
        sq_kind = 0;
        return "half flip: done";
    }
    return "";
}

int64 g_air_since = 0;
int64 g_wd_phase = 0;
int64 g_wd_t = 0;
std::string recovery_tick(Me& m, bool wd, int64 now, Ctl& c) {
    c = ctl_user();
    V3 tf = m.f;
    if (vlen(vflat(m.v)) > 350.0) tf = vflat(m.v);
    tf = vnorm(vflat(tf));
    if (vlen(tf) < 0.5) tf = v3(1.0, 0.0, 0.0);
    float64 h = m.p.z - 17.0;
    float64 disc = m.v.z * m.v.z - 2.0 * GRAV * h;
    float64 tg = disc > 0.0 ? (m.v.z + sqrt(disc)) / (-GRAV) : 99.0;
    if (wd && tg < 0.6) {
        float64 tilt = 0.12;
        tf = vnorm(vadd(vmul(tf, cos(tilt)), v3(0.0, 0.0, sin(tilt))));
    }
    orient(m, tf, v3(0.0, 0.0, 1.0), gv("rc_gain"), c);
    if (wd && !m.dj) {
        float64 lead = gv("wd_lead") / 1000.0;
        if (g_wd_phase == 0 && tg < lead && m.v.z < -100.0 && m.u.z > 0.75) { g_wd_phase = 1; g_wd_t = now; }
    }
    if (g_wd_phase == 1) {
        int64 dt = now - g_wd_t;
        c.jump = dt >= 12 && dt < 70;
        c.pi = -1.0; c.ya = 0.0; c.ro = 0.0; c.df = 1.0; c.dr = 0.0;
        if (dt >= 70) g_wd_phase = 2;
        return "wave dash";
    }
    return std::format("recovery  ground in {:.2f}s", tg);
}

const float64 NN_STEP_MS = 1000.0 / 15.0;

uint64 g_nn_car = 0;

std::vector<float32> g_nn_w;
std::vector<int64> g_nn_sz;
int64 g_nn_in = 0;
bool g_nn_ready = false;
bool g_nn_busy = false;
std::string g_nn_status = "not loaded";
std::string g_nn_loaded = "";
std::string g_nn_note = "";
std::vector<std::string> g_nn_list;
float64 g_nn_ms = 0.0;
mutex g_nn_m;
std::string g_nn_kind = "";
std::string g_nn_parity = "";

std::string meta_val(const std::string& meta, const std::string& key) {
    int64 p = meta.find(key + "=");
    if (p < 0) return "";
    int64 e = meta.find("\n", p);
    if (e < 0) e = meta.size();
    std::string v = meta.substr(p + key.size() + 1, e - p - key.size() - 1);
    if (v.size() > 0 && v.substr(v.size() - 1, 1) == "\r") v = v.substr(0, v.size() - 1);
    return v;
}

std::vector<float32> g_nn_a;
std::vector<float32> g_nn_b;
void nn_run(std::vector<float32>& W, std::vector<int64>& sz, std::vector<float32>& obs, bool ln, float64 slope) {
    int64 t0 = perf_time();
    g_nn_m.lock();
    if (g_nn_a.size() < 2048) { g_nn_a.resize(2048); g_nn_b.resize(2048); }
    for (int64 i = 0; i < sz[0]; i++) g_nn_a[i] = obs[i];
    int64 off = 0;
    int64 nl = sz.size() - 1;
    for (int64 L = 0; L < nl; L++) {
        int64 nin = sz[L]; int64 nout = sz[L + 1];
        int64 bo = off + nin * nout;
        for (int64 j = 0; j < nout; j++) g_nn_b[j] = W[bo + j];
        int64 n8 = (nout / 8) * 8;
        int64 wb = reinterpret_cast<int64>(&W[0]);
        int64 yb = reinterpret_cast<int64>(&g_nn_b[0]);
        int64 i = 0;
        while (i < nin) {
            float32 x0 = g_nn_a[i];
            float32 x1 = i + 1 < nin ? g_nn_a[i + 1] : 0.0f;
            if (x0 == 0.0f && x1 == 0.0f) { i = i + 2; continue; }
            int64 r0 = wb + (off + i * nout) * 4;
            int64 r1 = r0 + nout * 4;
            __m256 v0 = __m256_set1(static_cast<float64>(x0));
            if (i + 1 < nin) {
                __m256 v1 = __m256_set1(static_cast<float64>(x1));
                for (int64 j = 0; j < n8; j = j + 8) {
                    int64 jb = j * 4;
                    __m256 y = __m256_load(yb + jb);
                    y = y + v0 * __m256_load(r0 + jb) + v1 * __m256_load(r1 + jb);
                    __m256_store(yb + jb, y);
                }
                for (int64 j = n8; j < nout; j++) g_nn_b[j] = g_nn_b[j] + x0 * W[off + i * nout + j] + x1 * W[off + (i + 1) * nout + j];
            } else {
                for (int64 j = 0; j < n8; j = j + 8) {
                    int64 jb = j * 4;
                    __m256 y = __m256_load(yb + jb);
                    y = y + v0 * __m256_load(r0 + jb);
                    __m256_store(yb + jb, y);
                }
                for (int64 j = n8; j < nout; j++) g_nn_b[j] = g_nn_b[j] + x0 * W[off + i * nout + j];
            }
            i = i + 2;
        }
        off = bo + nout;
        if (L < nl - 1) {
            if (ln) {
                float64 mean = 0.0;
                for (int64 j = 0; j < nout; j++) mean = mean + static_cast<float64>(g_nn_b[j]);
                mean = mean / static_cast<float64>(nout);
                float64 var = 0.0;
                for (int64 j = 0; j < nout; j++) { float64 d = static_cast<float64>(g_nn_b[j]) - mean; var = var + d * d; }
                var = var / static_cast<float64>(nout);
                float64 inv = 1.0 / sqrt(var + 1e-5);
                int64 go = off; int64 beo = off + nout;
                for (int64 j = 0; j < nout; j++) {
                    float64 v = (static_cast<float64>(g_nn_b[j]) - mean) * inv * static_cast<float64>(W[go + j]) + static_cast<float64>(W[beo + j]);
                    g_nn_a[j] = static_cast<float32>(v > 0.0 ? v : v * slope);
                }
                off = off + 2 * nout;
            } else {
                for (int64 j = 0; j < nout; j++) g_nn_a[j] = g_nn_b[j] > 0.0f ? g_nn_b[j] : 0.0f;
            }
        }
    }
    g_nn_m.unlock();
    g_nn_ms = static_cast<float64>(perf_time() - t0) * 1000.0 / static_cast<float64>(perf_frequency());
}
void nn_logits(std::vector<float32>& obs) { nn_run(g_nn_w, g_nn_sz, obs, g_nn_kind == "od_a", 0.01); }

int64 nn_argmax(std::vector<bool>& mask, bool use_mask) {
    int64 best = -1;
    for (int64 j = 0; j < 90; j++) {
        if (use_mask && !mask[j]) continue;
        if (best < 0 || g_nn_b[j] > g_nn_b[best]) best = j;
    }
    return best < 0 ? 0 : best;
}
bool gal_is_carry(std::vector<float32>& o) {
    if (o.size() != 258) return false;
    float64 x = static_cast<float64>(o[72]) * 5000.0; float64 y = static_cast<float64>(o[73]) * 5000.0; float64 z = static_cast<float64>(o[74]) * 5000.0;
    return o[79] < 0.5f && sqrt(x * x + y * y + z * z) < 280.0 && static_cast<float64>(o[2]) * 5000.0 > 200.0;
}
std::string g_nn_top = "";
float64 g_nn_conf = 0.0;
float64 g_nn_ent = 0.0;
void nn_note_confidence(std::vector<bool>& mask, int64 chosen) {
    float64 mx = -1e30;
    for (int64 j = 0; j < 90; j++) if (mask[j] && static_cast<float64>(g_nn_b[j]) > mx) mx = static_cast<float64>(g_nn_b[j]);
    std::vector<float64> p; p.resize(90);
    float64 z = 0.0;
    for (int64 j = 0; j < 90; j++) { p[j] = mask[j] ? exp(static_cast<float64>(g_nn_b[j]) - mx) : 0.0; z = z + p[j]; }
    float64 ent = 0.0;
    for (int64 j = 0; j < 90; j++) { p[j] = p[j] / max(z, 1e-12); if (p[j] > 1e-9) ent = ent - p[j] * log(p[j]); }
    int64 a1 = -1; int64 a2 = -1; int64 a3 = -1;
    for (int64 j = 0; j < 90; j++) {
        if (a1 < 0 || p[j] > p[a1]) { a3 = a2; a2 = a1; a1 = j; }
        else if (a2 < 0 || p[j] > p[a2]) { a3 = a2; a2 = j; }
        else if (a3 < 0 || p[j] > p[a3]) a3 = j;
    }
    g_nn_conf = chosen >= 0 ? p[chosen] : 0.0;
    g_nn_ent = ent;
    g_nn_top = std::format("{}:{:.2f},{}:{:.2f},{}:{:.2f}", a1, a1 >= 0 ? p[a1] : 0.0, a2, a2 >= 0 ? p[a2] : 0.0, a3, a3 >= 0 ? p[a3] : 0.0);
}

int64 nn_argmax_roll(std::vector<bool>& mask, bool ground, float64 prev_roll, float64 margin) {
    int64 best = nn_argmax(mask, true);
    if (ground || margin <= 0.0 || g_lut.size() != 720) return best;
    float64 top = static_cast<float64>(g_nn_b[best]);
    int64 keep = -1; int64 start = -1;
    for (int64 j = 0; j < 90; j++) {
        if (!mask[j]) continue;
        float64 l = static_cast<float64>(g_nn_b[j]);
        if (l < top - margin) continue;
        float64 ro = g_lut[j * 8 + 4];
        if (prev_roll != 0.0 && ro == prev_roll) { if (keep < 0 || l > static_cast<float64>(g_nn_b[keep])) keep = j; }
        else if (prev_roll == 0.0 && ro != 0.0) { if (start < 0 || l > static_cast<float64>(g_nn_b[start])) start = j; }
    }
    if (keep >= 0) return keep;
    if (start >= 0) return start;
    return best;
}

bool nn_reverses(int64 j) {
    for (int64 k = 2; k < 5; k++) {
        float64 a = g_lut[j * 8 + k]; float64 b = g_gal_applied[k];
        if (a * b < 0.0) return true;
    }
    return false;
}
int64 nn_air_calm(std::vector<bool>& mask, int64 act, float64 margin) {
    if (g_lut.size() != 720 || !nn_reverses(act)) return act;
    float64 top = static_cast<float64>(g_nn_b[act]);
    int64 alt = -1;
    for (int64 j = 0; j < 90; j++) {
        if (!mask[j] || nn_reverses(j)) continue;
        if ((g_lut[j * 8 + 5] > 0.5) != (g_lut[act * 8 + 5] > 0.5) || (g_lut[j * 8 + 6] > 0.5) != (g_lut[act * 8 + 6] > 0.5)) continue;
        float64 l = static_cast<float64>(g_nn_b[j]);
        if (l < top - margin) continue;
        if (alt < 0 || l > static_cast<float64>(g_nn_b[alt])) alt = j;
    }
    return alt >= 0 ? alt : act;
}
std::string g_nn_roll_state = "";
bool gal_near_surface(std::vector<float32>& o, float64 d) {
    if (o.size() != 258) return false;
    float64 px = abs(static_cast<float64>(o[54]) * 5000.0); float64 py = abs(static_cast<float64>(o[55]) * 5000.0);
    float64 pz = static_cast<float64>(o[56]) * 5000.0;
    return pz < 17.0 + d || px > 4096.0 - d || py > 5120.0 - d;
}
std::string nn_roll_release(std::vector<float32>& o, float64 t_land, float64 t_ball) {
    float64 px = static_cast<float64>(o[54]) * 5000.0; float64 py = static_cast<float64>(o[55]) * 5000.0; float64 pz = static_cast<float64>(o[56]) * 5000.0;
    float64 vx = static_cast<float64>(o[63]) * 2300.0; float64 vy = static_cast<float64>(o[64]) * 2300.0; float64 vz = static_cast<float64>(o[65]) * 2300.0;
    float64 g = -650.0;
    float64 t_hit = 9.0;
    float64 z0 = pz - 40.0;
    if (z0 > 0.0) {
        float64 disc = vz * vz - 2.0 * g * z0;
        if (disc >= 0.0) { float64 t = (-vz - sqrt(disc)) / g; if (t > 0.0) t_hit = min(t_hit, t); }
    }
    float64 zc = 2044.0 - 40.0 - pz;
    if (vz > 0.0 && zc > 0.0) {
        float64 disc = vz * vz + 2.0 * g * zc;
        if (disc >= 0.0) { float64 t = (vz - sqrt(disc)) / (-g); if (t > 0.0) t_hit = min(t_hit, t); }
    }
    if (abs(vx) > 1.0) { float64 t = ((vx > 0.0 ? 4036.0 : -4036.0) - px) / vx; if (t > 0.0) t_hit = min(t_hit, t); }
    if (abs(vy) > 1.0) { float64 t = ((vy > 0.0 ? 5060.0 : -5060.0) - py) / vy; if (t > 0.0) t_hit = min(t_hit, t); }
    if (t_hit < t_land) return "landing";
    float64 rx = static_cast<float64>(o[72]) * 5000.0; float64 ry = static_cast<float64>(o[73]) * 5000.0; float64 rz = static_cast<float64>(o[74]) * 5000.0;
    float64 wx = static_cast<float64>(o[75]) * 2300.0; float64 wy = static_cast<float64>(o[76]) * 2300.0; float64 wz = static_cast<float64>(o[77]) * 2300.0;
    float64 dist = sqrt(rx * rx + ry * ry + rz * rz);
    if (dist < 1.0) return "ball";
    if (dist < 900.0 && -rz / dist > 0.5) return "reset";
    float64 closing = -(rx * wx + ry * wy + rz * wz) / dist;
    if (dist < 250.0 || (closing > 1.0 && dist / closing < t_ball)) return "ball";
    return "";
}
int64 nn_hold_roll(std::vector<float32>& o, std::vector<bool>& mask, int64 act, float64 prev_roll, float64 t_land, float64 t_ball) {
    if (o.size() != 258 || g_lut.size() != 720) return act;
    if (o[79] > 0.5f) { g_nn_roll_state = "ground"; return act; }
    if (g_lut[act * 8 + 5] > 0.5) { g_nn_roll_state = "flip"; return act; }
    if (gal_near_surface(o, gv("nn_hold_near"))) { g_nn_roll_state = "near ground / wall"; return act; }
    std::string why = nn_roll_release(o, t_land, t_ball);
    if (why.size() > 0) { g_nn_roll_state = "let go: " + why; return act; }
    float64 d = prev_roll > 0.0 ? 1.0 : (prev_roll < 0.0 ? -1.0 : g_lut[act * 8 + 4]);
    if (d == 0.0) { g_nn_roll_state = "waiting for first roll"; return act; }
    int64 best = -1;
    for (int64 j = 0; j < 90; j++) {
        if (!mask[j] || g_lut[j * 8 + 4] != d || g_lut[j * 8 + 5] > 0.5) continue;
        if (best < 0 || g_nn_b[j] > g_nn_b[best]) best = j;
    }
    g_nn_roll_state = d > 0.0 ? "holding roll right" : "holding roll left";
    return best >= 0 ? best : act;
}

int64 nn_forward(std::vector<float32>& obs) {
    nn_logits(obs);
    std::vector<bool> none;
    return nn_argmax(none, false);
}

std::vector<std::string> g_nn_notes;
void nn_scan_brains() {
    std::vector<std::string> d = dir_list("brains");
    std::vector<std::string> out;
    std::vector<std::string> notes;
    for (int64 i = 0; i < d.size(); i++) {
        std::string meta = file_read("brains/" + d[i] + "/meta.txt");
        if (meta.size() == 0 || d[i] == "od_b" || d[i] == "od_c") continue;
        out.push_back(d[i]);
        std::string sz = meta_val(meta, "sizes");
        std::string n = meta_val(meta, "note");
        int64 c = sz.find(",");
        std::string in = c > 0 ? sz.substr(0, c) : sz;
        notes.push_back((n.size() > 0 ? n : "no note") + "  |  " + in + " inputs");
    }
    g_nn_notes = notes;
    g_nn_list = out;
}

bool nn_load(const std::string& name) {
    g_nn_busy = true;
    g_nn_status = "loading " + name;
    std::string meta = file_read("brains/" + name + "/meta.txt");
    if (meta.size() == 0) { g_nn_status = "no brains/" + name + "/meta.txt"; g_nn_busy = false; return false; }
    int64 chunks = std::stoll(meta_val(meta, "chunks"));
    int64 floats = std::stoll(meta_val(meta, "floats"));
    std::vector<std::string> ss = split(meta_val(meta, "sizes"), ",");
    std::vector<int64> sz;
    for (int64 i = 0; i < ss.size(); i++) sz.push_back(std::stoll(ss[i]));
    std::string kind = meta_val(meta, "kind");
    bool ok_shape = sz.size() >= 3 && sz[sz.size() - 1] == 90;
    if (kind == "od_a") ok_shape = ok_shape && sz[0] == 258;
    else ok_shape = false;
    if (!ok_shape) {
        g_nn_status = "unsupported net " + kind + " " + meta_val(meta, "sizes");
        g_nn_busy = false;
        return false;
    }
    std::vector<float32> w;
    w.resize(floats);
    uint64 dst = reinterpret_cast<uint64>(&w[0]);
    int64 total = 0;
    for (int64 i = 0; i < chunks; i++) {
        std::vector<uint8> b = file_read_bytes(std::format("brains/{}/w{:02d}.bin", name, i));
        if (b.size() == 0 || total + b.size() > floats * 4) { g_nn_status = std::format("chunk {} unreadable", i); g_nn_busy = false; return false; }
        memcpy(reinterpret_cast<void*>(dst + static_cast<uint64>(total)), reinterpret_cast<void*>(reinterpret_cast<uint64>(&b[0])), b.size());
        total += b.size();
    }
    if (total != floats * 4) { g_nn_status = "short read"; g_nn_busy = false; return false; }
    g_nn_m.lock();
    g_nn_w = w;
    g_nn_sz = sz;
    g_nn_in = sz[0];
    g_nn_kind = kind;
    g_nn_ready = true;
    g_nn_loaded = name;
    g_nn_note = meta_val(meta, "note");
    g_nn_m.unlock();
    g_nn_status = std::format("{} ready ({}, {} inputs, {:.1f}M weights)", name, kind, sz[0], static_cast<float64>(floats) / 1e6);
    std::string pb = meta_val(meta, "probe_best");
    if (pb.size() > 0) {
        std::vector<float32> probe;
        for (int64 i = 0; i < sz[0]; i++) probe.push_back(static_cast<float32>(static_cast<float64>((i * 37) % 101) / 50.0 - 1.0));
        nn_logits(probe);
        int64 best = 0;
        for (int64 j = 1; j < 90; j++) if (g_nn_b[j] > g_nn_b[best]) best = j;
        float64 want = std::stod(meta_val(meta, "probe_logit"));
        bool ok = best == std::stoll(pb) && abs(static_cast<float64>(g_nn_b[best]) - want) < 1e-3;
        g_nn_parity = ok ? std::format("parity ok ({} / {:.4f})", best, g_nn_b[best]) : std::format("PARITY FAIL: got {} / {:.4f}, want {} / {:.4f}", best, g_nn_b[best], pb, want);
        g_nn_status = g_nn_status + "  |  " + g_nn_parity;
        if (!ok) { g_nn_ready = false; g_nn_busy = false; return false; }
    }
    g_nn_busy = false;
    return true;
}

std::vector<float64> g_lut;
void nn_build_lut() {
    g_lut.clear();
    std::vector<float64> tri = {-1.0, 0.0, 1.0};
    for (int64 a = 0; a < 3; a++) for (int64 s = 0; s < 3; s++) for (int64 bo = 0; bo < 2; bo++) for (int64 hb = 0; hb < 2; hb++) {
        float64 th = tri[a]; float64 st = tri[s];
        if (bo == 1 && th != 1.0) continue;
        std::vector<float64> r = {th, st, 0.0, st, 0.0, 0.0, static_cast<float64>(bo), static_cast<float64>(hb)};
        for (int64 k = 0; k < 8; k++) g_lut.push_back(r[k]);
    }
    for (int64 p = 0; p < 3; p++) for (int64 y = 0; y < 3; y++) for (int64 r = 0; r < 3; r++) for (int64 j = 0; j < 2; j++) for (int64 bo = 0; bo < 2; bo++) {
        float64 pi = tri[p]; float64 ya = tri[y]; float64 ro = tri[r];
        if (j == 1 && ya != 0.0) continue;
        if (pi == 0.0 && ro == 0.0 && j == 0) continue;
        float64 hb = (j == 1 && (pi != 0.0 || ya != 0.0 || ro != 0.0)) ? 1.0 : 0.0;
        std::vector<float64> rr = {bo == 1 ? 1.0 : 0.0, ya, pi, ya, ro, static_cast<float64>(j), static_cast<float64>(bo), hb};
        for (int64 k = 0; k < 8; k++) g_lut.push_back(rr[k]);
    }
}

std::vector<float64> NN_PADS = {0.0, -4240.0, -1792.0, -4184.0, 1792.0, -4184.0, -3072.0, -4096.0, 3072.0, -4096.0, -940.0, -3308.0, 940.0, -3308.0,
    0.0, -2816.0, -3584.0, -2484.0, 3584.0, -2484.0, -1788.0, -2300.0, 1788.0, -2300.0, -2048.0, -1036.0, 0.0, -1024.0, 2048.0, -1036.0,
    -3584.0, 0.0, -1024.0, 0.0, 1024.0, 0.0, 3584.0, 0.0, -2048.0, 1036.0, 0.0, 1024.0, 2048.0, 1036.0, -1788.0, 2300.0, 1788.0, 2300.0,
    -3584.0, 2484.0, 3584.0, 2484.0, 0.0, 2816.0, -940.0, 3310.0, 940.0, 3308.0, -3072.0, 4096.0, 3072.0, 4096.0, -1792.0, 4184.0,
    1792.0, 4184.0, 0.0, 4240.0};
void nn_pad_timers(std::vector<float64>& out) {
    out.clear();
    int64 now = get_tickcount64();
    update_pads(now);
    g_pad_m.lock();
    for (int64 k = 0; k < 34; k++) {
        float64 px = NN_PADS[k * 2]; float64 py = NN_PADS[k * 2 + 1];
        int64 best = -1; float64 bd = 250.0 * 250.0;
        for (int64 i = 0; i < g_pads.size(); i++) {
            float64 dx = g_pads[i].x - px; float64 dy = g_pads[i].y - py;
            float64 d = dx * dx + dy * dy;
            if (d < bd) { bd = d; best = i; }
        }
        float64 cd = 0.0;
        if (best >= 0 && g_pads[best].picked) {
            if (g_pads[best].known) cd = max(0.0, g_pads[best].delay - static_cast<float64>(now - g_pads[best].t_pick) / 1000.0);
            else cd = g_pads[best].delay * 0.5;
        }
        out.push_back(cd);
    }
    g_pad_m.unlock();
}

bool comp_active(uint64 car, uint64 off) {
    uint64 c = g_g.ru64(car + off);
    if (!valid_ptr(c)) return false;
    return (g_g.ru32(c + COMP_ACTIVE) & 0x10u) != 0 || (g_g.ru8(c + COMP_REP_ACTIVE) & 1u) != 0;
}
struct NnFlags {
    bool has_flipped; bool has_dj; float64 flip_t; float64 air_t; float64 hb_val; float64 air_tot;
    int64 last_ms; bool was_ground;
};
NnFlags g_nf;
void nn_flags_reset() {
    g_nf.has_flipped = false; g_nf.has_dj = false; g_nf.flip_t = 9.0; g_nf.air_t = 0.0; g_nf.hb_val = 0.0; g_nf.air_tot = 0.0;
    g_nf.last_ms = 0; g_nf.was_ground = true;
}
void nn_track(Me& m, int64 now, bool hb_held) {
    float64 dt = g_nf.last_ms == 0 ? 0.0 : clamp(static_cast<float64>(now - g_nf.last_ms) / 1000.0, 0.0, 0.1);
    g_nf.last_ms = now;
    bool dodge = comp_active(g_nn_car, V_DODGE);
    bool djump = comp_active(g_nn_car, V_DJUMP);
    bool jumping = comp_active(g_nn_car, V_JUMP);
    if (m.ground) { g_nf.has_flipped = false; g_nf.has_dj = false; g_nf.air_t = 0.0; g_nf.flip_t = 9.0; g_nf.air_tot = 0.0; }
    else {
        g_nf.air_tot = g_nf.air_tot + dt;
        if (dodge && !g_nf.has_flipped) { g_nf.has_flipped = true; g_nf.flip_t = 0.0; }
        if (djump) g_nf.has_dj = true;
        if (m.jumped && !jumping) g_nf.air_t = g_nf.air_t + dt;
    }
    if (g_nf.has_flipped) g_nf.flip_t = g_nf.flip_t + dt;
    g_nf.hb_val = clamp(g_nf.hb_val + (hb_held ? 5.0 : -2.0) * dt, 0.0, 1.0);
    g_nf.was_ground = m.ground;
}

struct NnCar { V3 p; V3 v; V3 w; V3 f; V3 r; V3 u; float64 boost; bool ground; bool boosting; bool sonic; bool jumped; bool dj; };
bool nn_read_car(uint64 c, bool local, NnCar& o) {
    RBS r = g_g.__rvm<RBS>(c + RB_STATE);
    if (!is_finite(r.px) || abs(r.px) > 20000.0) return false;
    float64 x = r.qx; float64 y = r.qy; float64 z = r.qz; float64 w = r.qw;
    o.f = v3(1.0 - 2.0 * (y * y + z * z), 2.0 * (x * y + w * z), 2.0 * (x * z - w * y));
    o.r = v3(2.0 * (x * y - w * z), 1.0 - 2.0 * (x * x + z * z), 2.0 * (y * z + w * x));
    o.u = v3(2.0 * (x * z + w * y), 2.0 * (y * z - w * x), 1.0 - 2.0 * (x * x + y * y));
    o.p = v3(r.px, r.py, r.pz); o.v = v3(r.vx, r.vy, r.vz); o.w = v3(r.wx, r.wy, r.wz);
    uint32 fl = g_g.ru32(c + V_FLAGS);
    o.ground = (fl & 0x10u) != 0;
    o.sonic = (fl & 0x20u) != 0;
    o.jumped = (fl & 0x4u) != 0;
    o.dj = (fl & 0x8u) != 0;
    uint64 bc = g_g.ru64(c + V_BOOST);
    o.boost = 0.0;
    o.boosting = false;
    if (valid_ptr(bc)) {
        if (local) o.boost = static_cast<float64>(g_g.rf32(bc + BOOST_CUR)) * 100.0;
        else o.boost = static_cast<float64>(g_g.ru8(bc + BOOST_REP)) / 255.0 * 100.0;
        o.boosting = (g_g.ru32(bc + COMP_ACTIVE) & 0x10u) != 0 || (g_g.ru8(bc + COMP_REP_ACTIVE) & 1u) != 0;
    }
    return true;
}
float64 g_nn_mx = 1.0;
float64 g_nn_my = 1.0;
V3 nn_inv(V3 a) { return v3(a.x * g_nn_mx, a.y * g_nn_my, a.z); }
void nn_push3(std::vector<float32>& o, V3 a, float64 sx, float64 sy, float64 sz) {
    o.push_back(static_cast<float32>(a.x * sx)); o.push_back(static_cast<float32>(a.y * sy)); o.push_back(static_cast<float32>(a.z * sz));
}
void nn_car_obs(std::vector<float32>& o, NnCar& c) {
    nn_push3(o, nn_inv(c.p), 1.0 / 4096.0, 1.0 / 6000.0, 1.0 / 2044.0);
    nn_push3(o, nn_inv(c.f), 1.0, 1.0, 1.0);
    nn_push3(o, nn_inv(c.u), 1.0, 1.0, 1.0);
    nn_push3(o, nn_inv(c.v), 1.0 / 2300.0, 1.0 / 2300.0, 1.0 / 2300.0);
    nn_push3(o, nn_inv(c.w), 1.0 / 5.5, 1.0 / 5.5, 1.0 / 5.5);
    o.push_back(static_cast<float32>(c.boost / 100.0));
    o.push_back(0.0f);
    o.push_back(c.ground ? 1.0f : 0.0f);
    o.push_back(c.boosting ? 1.0f : 0.0f);
    o.push_back(c.sonic ? 1.0f : 0.0f);
}

std::vector<float64> g_nn_prev = {0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0};
std::string g_nn_opp = "";
std::vector<float32> g_nn_obs;
bool nn_build_obs(Me& m, std::vector<float32>& o) {
    o.clear();
    int64 team = m.team < 0 ? 0 : m.team;
    g_nn_mx = (team == 1) != S("nn_mirror") ? -1.0 : 1.0;
    g_nn_my = team == 1 ? -1.0 : 1.0;
    uint64 ba = g_g.ru64(g_ge + GE_BALLS);
    uint64 b = g_g.ru64(ba);
    if (!valid_ptr(b)) return false;
    RBS br = g_g.__rvm<RBS>(b + RB_STATE);
    nn_push3(o, nn_inv(v3(br.px, br.py, br.pz)), 1.0 / 4096.0, 1.0 / 6000.0, 1.0 / 2044.0);
    nn_push3(o, nn_inv(v3(br.vx, br.vy, br.vz)), 1.0 / 2300.0, 1.0 / 2300.0, 1.0 / 2300.0);
    nn_push3(o, nn_inv(v3(br.wx, br.wy, br.wz)), 1.0 / 5.5, 1.0 / 5.5, 1.0 / 5.5);
    std::vector<float64> pt;
    nn_pad_timers(pt);
    for (int64 k = 0; k < 34; k++) o.push_back(static_cast<float32>(pt[team == 1 ? 33 - k : k] / 10.0));
    bool has_flip = !g_nf.has_dj && !g_nf.has_flipped && g_nf.air_t < 1.25;
    bool holding_jump = g_nn_prev[5] > 0.5;
    o.push_back(holding_jump ? 1.0f : 0.0f);
    o.push_back(static_cast<float32>(g_nf.hb_val));
    o.push_back(m.jumped ? 1.0f : 0.0f);
    o.push_back(comp_active(g_nn_car, V_JUMP) ? 1.0f : 0.0f);
    o.push_back(g_nf.has_flipped ? 1.0f : 0.0f);
    o.push_back(g_nf.has_flipped && g_nf.flip_t < 0.65 ? 1.0f : 0.0f);
    o.push_back(g_nf.has_dj ? 1.0f : 0.0f);
    o.push_back(!m.ground && !holding_jump && has_flip ? 1.0f : 0.0f);
    o.push_back(static_cast<float32>(min(g_nf.air_t, 1.25)));
    NnCar me;
    if (!nn_read_car(g_nn_car, true, me)) return false;
    nn_car_obs(o, me);
    uint64 ca = g_g.ru64(g_ge + GE_CARS);
    int32 cn = g_g.r32(g_ge + GE_CARS + 8);
    NnCar opp; bool have = false; float64 bd = 1e18;
    V3 bpos = v3(br.px, br.py, br.pz);
    for (int64 i = 0; i < cn && i < 16; i++) {
        uint64 c = g_g.ru64(ca + static_cast<uint64>(i) * 8);
        if (!valid_ptr(c) || c == g_nn_car) continue;
        if (car_team(c) == team) continue;
        NnCar t;
        if (!nn_read_car(c, false, t)) continue;
        float64 d = vlen(vsub(t.p, bpos));
        if (d < bd) { bd = d; opp = t; have = true; }
    }
    if (!have) {
        float64 gy = team == 1 ? -5000.0 : 5000.0;
        opp.p = gv("nn_ghost") > 0.5 ? v3(-3800.0, gy * 0.2, 17.0) : v3(0.0, gy, 17.0); opp.v = v3(0.0, 0.0, 0.0); opp.w = v3(0.0, 0.0, 0.0);
        opp.f = v3(0.0, team == 1 ? 1.0 : -1.0, 0.0); opp.u = v3(0.0, 0.0, 1.0);
        opp.boost = 33.0; opp.ground = true; opp.boosting = false; opp.sonic = false;
        g_nn_opp = "ghost (no opponent)";
    } else g_nn_opp = std::format("opponent {:.0f} uu from ball", bd);
    nn_car_obs(o, opp);
    if (g_nn_in == 106) {
        for (int64 k = 0; k < 8; k++) o.push_back(static_cast<float32>(g_nn_prev[k]));
        V3 dp = v3(static_cast<float64>(o[0]) * 4096.0 - static_cast<float64>(o[52]) * 4096.0,
                   static_cast<float64>(o[1]) * 6000.0 - static_cast<float64>(o[53]) * 6000.0,
                   static_cast<float64>(o[2]) * 2044.0 - static_cast<float64>(o[54]) * 2044.0);
        V3 dv = vmul(v3(static_cast<float64>(o[3] - o[61]), static_cast<float64>(o[4] - o[62]), static_cast<float64>(o[5] - o[63])), 2300.0);
        V3 fw = v3(o[55], o[56], o[57]);
        V3 up = v3(o[58], o[59], o[60]);
        V3 sd = vcross(fw, up);
        o.push_back(static_cast<float32>(vdot(dp, fw) / 4096.0));
        o.push_back(static_cast<float32>(vdot(dp, sd) / 4096.0));
        o.push_back(static_cast<float32>(vdot(dp, up) / 4096.0));
        o.push_back(static_cast<float32>(vdot(dv, fw) / 2300.0));
        o.push_back(static_cast<float32>(vdot(dv, sd) / 2300.0));
        o.push_back(static_cast<float32>(vdot(dv, up) / 2300.0));
    }
    return o.size() == g_nn_in;
}

const float64 GAL_POS = 1.0 / 5000.0;
const float64 GAL_VEL = 1.0 / 2300.0;
const float64 GAL_ANG = 1.0 / 3.0;
const float64 GAL_DELAY_MS = 7.0 * 1000.0 / 120.0;

std::unordered_map<uint64, float64> g_gal_air;
int64 g_gal_air_ms = 0;
void gal_air_update(uint64 car, bool ground, float64 dt) {
    if (ground) g_gal_air[car] = 0.0;
    else { float64 a = g_gal_air.contains(car) ? g_gal_air[car] : 0.0; g_gal_air[car] = a + dt; }
}
bool gal_has_flip_or_jump(NnCar& c, float64 air, bool flipped) {
    if (c.ground) return true;
    if (flipped || c.dj) return false;
    float64 since_jump = c.jumped ? air : 0.0;
    return since_jump < 1.25;
}

void gal_push3(std::vector<float32>& o, V3 a, float64 k) {
    o.push_back(static_cast<float32>(a.x * k)); o.push_back(static_cast<float32>(a.y * k)); o.push_back(static_cast<float32>(a.z * k));
}
V3 gal_inv(V3 a, bool inv) { if (!inv) return a; return v3(-a.x, -a.y, a.z); }
V3 gal_local(NnCar& c, V3 v) { return v3(vdot(c.f, v), vdot(c.r, v), vdot(c.u, v)); }

void gal_player(std::vector<float32>& o, NnCar& c, bool inv, V3 bpos, V3 bvel, bool fj, bool demoed) {
    gal_push3(o, gal_inv(c.p, inv), GAL_POS);
    gal_push3(o, gal_inv(c.f, inv), 1.0);
    gal_push3(o, gal_inv(c.u, inv), 1.0);
    gal_push3(o, gal_inv(c.v, inv), GAL_VEL);
    gal_push3(o, gal_inv(c.w, inv), GAL_ANG);
    gal_push3(o, gal_local(c, c.w), GAL_ANG);
    gal_push3(o, gal_local(c, vsub(bpos, c.p)), GAL_POS);
    gal_push3(o, gal_local(c, vsub(bvel, c.v)), GAL_VEL);
    o.push_back(static_cast<float32>(c.boost / 100.0));
    o.push_back(c.ground ? 1.0f : 0.0f);
    o.push_back(fj ? 1.0f : 0.0f);
    o.push_back(demoed ? 1.0f : 0.0f);
    o.push_back(c.jumped ? 1.0f : 0.0f);
}
void gal_empty(std::vector<float32>& o) { for (int64 i = 0; i < 29; i++) o.push_back(0.0f); }

std::vector<float64> g_gal_applied = {0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0};
bool g_gal_self_fj = true;
float64 g_gal_self_boost = 0.0;
bool g_gal_self_ground = true;

std::unordered_map<uint64, NnCar> g_gal_last;
std::unordered_map<uint64, int64> g_gal_last_t;
std::unordered_map<uint64, int64> g_gal_last_team;
uint64 g_gal_last_ge = 0;

bool gal_build_obs(Me& m, std::vector<float32>& o, float64 dt) {
    o.clear();
    int64 tnow = now_ms();
    if (g_ge != g_gal_last_ge) { g_gal_last.clear(); g_gal_last_t.clear(); g_gal_last_team.clear(); g_gal_last_ge = g_ge; }
    int64 team = m.team < 0 ? 0 : m.team;
    bool inv = team == 1;
    uint64 ba = g_g.ru64(g_ge + GE_BALLS);
    uint64 b = g_g.ru64(ba);
    if (!valid_ptr(b)) return false;
    RBS br = g_g.__rvm<RBS>(b + RB_STATE);
    V3 bpos = v3(br.px, br.py, br.pz); V3 bvel = v3(br.vx, br.vy, br.vz);
    gal_push3(o, gal_inv(bpos, inv), GAL_POS);
    gal_push3(o, gal_inv(bvel, inv), GAL_VEL);
    gal_push3(o, gal_inv(v3(br.wx, br.wy, br.wz), inv), GAL_ANG);
    for (int64 k = 0; k < 8; k++) o.push_back(static_cast<float32>(g_gal_applied[k]));
    std::vector<float64> pt;
    nn_pad_timers(pt);
    std::vector<float64> pads;
    for (int64 k = 0; k < 34; k++) pads.push_back(pt[inv ? 33 - k : k]);
    for (int64 k = 0; k < 34; k++) o.push_back(static_cast<float32>(pads[k] <= 0.0 ? 1.0 : 1.0 / (1.0 + pads[k])));
    NnCar me;
    if (!nn_read_car(g_nn_car, true, me)) return false;
    {
        std::vector<int64> big = {3, 4, 15, 18, 29, 30};
        V3 mp = gal_inv(me.p, inv);
        V3 best = v3(0.0, 0.0, 0.0);
        float64 bd = 1500.0 * 1500.0;
        for (int64 i = 0; i < 6; i++) {
            int64 k = big[i];
            if (pads[k] > 0.0) continue;
            V3 pp = v3(NN_PADS[k * 2], NN_PADS[k * 2 + 1], 73.0);
            float64 dx = pp.x - mp.x; float64 dy = pp.y - mp.y;
            float64 d2 = dx * dx + dy * dy;
            if (d2 <= bd) { bd = d2; best = vsub(pp, mp); }
        }
        gal_push3(o, best, GAL_POS);
    }
    float64 self_air = g_nf.air_tot;
    bool self_fj = me.ground || (!g_nf.has_flipped && !g_nf.has_dj && (me.jumped ? self_air : 0.0) < 1.25);
    g_gal_self_fj = self_fj; g_gal_self_boost = me.boost; g_gal_self_ground = me.ground;
    gal_player(o, me, inv, bpos, bvel, self_fj, false);
    uint64 ca = g_g.ru64(g_ge + GE_CARS);
    int32 cn = g_g.r32(g_ge + GE_CARS + 8);
    std::vector<NnCar> mates; std::vector<NnCar> opps;
    std::vector<float64> md; std::vector<float64> od;
    std::vector<bool> mfj; std::vector<bool> ofj;
    std::vector<bool> mdem; std::vector<bool> odem;
    std::unordered_map<uint64, bool> seen;
    for (int64 i = 0; i < cn && i < 16; i++) {
        uint64 c = g_g.ru64(ca + static_cast<uint64>(i) * 8);
        if (!valid_ptr(c) || c == g_nn_car) continue;
        NnCar t;
        if (!nn_read_car(c, false, t)) continue;
        gal_air_update(c, t.ground, dt);
        bool fj = gal_has_flip_or_jump(t, g_gal_air[c], comp_active(c, V_DODGE));
        float64 d = vlen(vsub(t.p, bpos));
        int64 ct = car_team(c);
        uint64 cp = g_g.ru64(c + V_PRI);
        if (valid_ptr(cp)) { seen[cp] = true; g_gal_last[cp] = t; g_gal_last_t[cp] = tnow; g_gal_last_team[cp] = ct; }
        if (ct == team) { mates.push_back(t); md.push_back(d); mfj.push_back(fj); mdem.push_back(false); }
        else { opps.push_back(t); od.push_back(d); ofj.push_back(fj); odem.push_back(false); }
    }
    {
        uint64 mypri = g_g.ru64(g_nn_car + V_PRI);
        uint64 pa = g_g.ru64(g_ge + GE_PRIS);
        int32 pn = g_g.r32(g_ge + GE_PRIS + 8);
        for (int64 i = 0; i < pn && i < 16; i++) {
            uint64 p = g_g.ru64(pa + static_cast<uint64>(i) * 8);
            if (!valid_ptr(p) || p == mypri || seen.contains(p) || !g_gal_last.contains(p)) continue;
            if (tnow - g_gal_last_t[p] > 3500) continue;
            NnCar t = g_gal_last[p];
            t.v = v3(0.0, 0.0, 0.0); t.w = v3(0.0, 0.0, 0.0); t.boost = 0.0; t.ground = false; t.jumped = false; t.dj = false;
            float64 d = vlen(vsub(t.p, bpos));
            if (g_gal_last_team[p] == team) { mates.push_back(t); md.push_back(d); mfj.push_back(false); mdem.push_back(true); }
            else { opps.push_back(t); od.push_back(d); ofj.push_back(false); odem.push_back(true); }
        }
    }
    int64 ndem = 0;
    for (int64 i = 0; i < mdem.size(); i++) if (mdem[i]) ndem++;
    for (int64 i = 0; i < odem.size(); i++) if (odem[i]) ndem++;
    std::string dem_s = "";
    if (ndem > 0) dem_s = std::format(", {} demolished", ndem);
    g_nn_opp = std::format("{} teammate(s), {} opponent(s)", mates.size(), opps.size()) + dem_s;
    if (opps.size() == 0) {
        NnCar g;
        float64 gy = team == 1 ? -5000.0 : 5000.0;
        g.p = gv("nn_ghost") > 0.5 ? v3(-3800.0, gy * 0.2, 17.0) : v3(0.0, gy, 17.0);
        g.v = v3(0.0, 0.0, 0.0); g.w = v3(0.0, 0.0, 0.0);
        g.f = v3(0.0, team == 1 ? 1.0 : -1.0, 0.0); g.u = v3(0.0, 0.0, 1.0);
        g.r = v3(team == 1 ? -1.0 : 1.0, 0.0, 0.0);
        g.boost = 33.0; g.ground = true; g.boosting = false; g.sonic = false; g.jumped = false; g.dj = false;
        opps.push_back(g); od.push_back(0.0); ofj.push_back(true); odem.push_back(false);
        g_nn_opp = std::format("{} teammate(s), ghost opponent", mates.size());
    }
    for (int64 s = 0; s < 2; s++) {
        int64 bi = -1;
        for (int64 i = 0; i < mates.size(); i++) if (md[i] >= 0.0 && (bi < 0 || md[i] < md[bi])) bi = i;
        if (bi >= 0) { gal_player(o, mates[bi], inv, bpos, bvel, mfj[bi], mdem[bi]); md[bi] = -1.0; } else gal_empty(o);
    }
    for (int64 s = 0; s < 3; s++) {
        int64 bi = -1;
        for (int64 i = 0; i < opps.size(); i++) if (od[i] >= 0.0 && (bi < 0 || od[i] < od[bi])) bi = i;
        if (bi >= 0) { gal_player(o, opps[bi], inv, bpos, bvel, ofj[bi], odem[bi]); od[bi] = -1.0; } else gal_empty(o);
    }
    int64 now = now_ms();
    std::vector<float64> ts = {0.25, 0.5, 1.0, 1.5, 2.0};
    bool have_pred = bot_predict(now);
    float64 age = static_cast<float64>(now - g_bp_t) / 1000.0;
    for (int64 i = 0; i < 5; i++) {
        V3 pp = bpos; V3 pv = bvel;
        if (have_pred) {
            int64 k = static_cast<int64>(round((ts[i] + age) / SIM_DT)) - 1;
            int64 n = g_bpx.size();
            if (k >= 1 && k < n - 1) {
                pp = bp_at(k);
                pv = vmul(vsub(bp_at(k + 1), bp_at(k - 1)), 1.0 / (2.0 * SIM_DT));
            } else if (n > 0) {
                pp = bp_at(n - 1); pv = v3(0.0, 0.0, 0.0);
            }
        }
        gal_push3(o, gal_inv(pp, inv), GAL_POS);
        gal_push3(o, gal_inv(pv, inv), GAL_VEL);
    }
    return o.size() == 258;
}

std::vector<bool> gal_mask(bool ground, float64 boost, bool fj) {
    std::vector<bool> r;
    for (int64 i = 0; i < 90; i++) {
        float64 th = g_lut[i * 8]; float64 ya = g_lut[i * 8 + 3]; float64 jp = g_lut[i * 8 + 5];
        float64 bo = g_lut[i * 8 + 6]; float64 hb = g_lut[i * 8 + 7];
        bool is_ground = i < 24;
        bool air = (i > 24 && jp < 0.5) || (is_ground && th == bo && ((ya != 0.0) == (hb > 0.5)));
        bool v = ground ? is_ground : air;
        if (boost <= 0.0 && bo > 0.5) v = false;
        if (fj && jp > 0.5) v = true;
        r.push_back(v);
    }
    return r;
}

std::vector<int64> g_mir_neg;
std::vector<int64> g_mir_pad;
std::vector<int64> g_mir_act;
void mir_build() {
    std::vector<int64> head = {0, 3, 7, 8, 10, 12, 13, 51};
    g_mir_neg = head;
    std::vector<int64> bases = {54, 83, 112, 141, 170, 199};
    std::vector<int64> rel = {0, 3, 6, 9, 13, 14, 15, 17, 19, 22};
    for (int64 i = 0; i < bases.size(); i++) for (int64 k = 0; k < rel.size(); k++) g_mir_neg.push_back(bases[i] + rel[k]);
    for (int64 s = 0; s < 5; s++) { g_mir_neg.push_back(228 + 6 * s); g_mir_neg.push_back(231 + 6 * s); }
    g_mir_pad.clear();
    for (int64 k = 0; k < 34; k++) {
        int64 best = 0; float64 bd = 1e18;
        for (int64 j = 0; j < 34; j++) {
            float64 dx = NN_PADS[j * 2] + NN_PADS[k * 2]; float64 dy = NN_PADS[j * 2 + 1] - NN_PADS[k * 2 + 1];
            if (dx * dx + dy * dy < bd) { bd = dx * dx + dy * dy; best = j; }
        }
        g_mir_pad.push_back(best);
    }
    g_mir_act.clear();
    if (g_lut.size() != 720) nn_build_lut();
    for (int64 i = 0; i < 90; i++) {
        int64 hit = i;
        for (int64 j = 0; j < 90; j++) {
            bool same = true;
            for (int64 k = 0; k < 8 && same; k++) {
                float64 want = g_lut[i * 8 + k];
                if (k == 1 || k == 3 || k == 4) want = -want;
                if (abs(g_lut[j * 8 + k] - want) > 1e-6) same = false;
            }
            if (same) { hit = j; break; }
        }
        g_mir_act.push_back(hit);
    }
}
void mir_obs(std::vector<float32>& o, std::vector<float32>& m) {
    if (g_mir_act.size() != 90) mir_build();
    m = o;
    for (int64 i = 0; i < g_mir_neg.size(); i++) m[g_mir_neg[i]] = -m[g_mir_neg[i]];
    for (int64 k = 0; k < 34; k++) m[17 + k] = o[17 + g_mir_pad[k]];
}
void nn_logsoft90(std::vector<float64>& out) {
    out.resize(90);
    float64 mx = static_cast<float64>(g_nn_b[0]);
    for (int64 j = 1; j < 90; j++) mx = max(mx, static_cast<float64>(g_nn_b[j]));
    float64 s = 0.0;
    for (int64 j = 0; j < 90; j++) s = s + exp(static_cast<float64>(g_nn_b[j]) - mx);
    float64 lse = mx + log(s);
    for (int64 j = 0; j < 90; j++) out[j] = static_cast<float64>(g_nn_b[j]) - lse;
}
bool gal_is_kickoff(std::vector<float32>& o) {
    if (o.size() != 258) return false;
    float64 bx = abs(static_cast<float64>(o[0])) * 5000.0; float64 by = abs(static_cast<float64>(o[1])) * 5000.0;
    float64 vx = static_cast<float64>(o[3]); float64 vy = static_cast<float64>(o[4]); float64 vz = static_cast<float64>(o[5]);
    return bx < 50.0 && by < 50.0 && sqrt(vx * vx + vy * vy + vz * vz) * 2300.0 < 10.0;
}
void nn_logits_mirrored(std::vector<float32>& o) {
    if (o.size() != 258) return;
    std::vector<float64> la; nn_logsoft90(la);
    float64 ms = g_nn_ms;
    std::vector<float32> m;
    mir_obs(o, m);
    nn_logits(m);
    std::vector<float64> lb; nn_logsoft90(lb);
    for (int64 j = 0; j < 90; j++) g_nn_b[j] = static_cast<float32>(la[j] + lb[g_mir_act[j]]);
    g_nn_ms = g_nn_ms + ms;
}

std::vector<float32> g_ch_w;
std::vector<int64> g_ch_sz;
bool g_ch_ready = false;
bool g_ch_failed = false;
bool g_rp_failed = false;
bool g_ch_on = false;
int64 g_ch_switch_tk = -100000;
int64 g_ch_switches = 0;

void ch_logits(std::vector<float32>& o) {
    bool mirrored = o[54] > 0.0f;
    std::vector<float32> m;
    if (g_mir_act.size() != 90) mir_build();
    if (mirrored) mir_obs(o, m); else m = o;
    std::vector<float32> c;
    for (int64 i = 0; i < 51; i++) c.push_back(m[i]);
    for (int64 i = 54; i < 228; i++) c.push_back(m[i]);
    nn_run(g_ch_w, g_ch_sz, c, true, 0.0);
    if (mirrored) {
        std::vector<float32> t;
        for (int64 j = 0; j < 90; j++) t.push_back(g_nn_b[j]);
        for (int64 j = 0; j < 90; j++) g_nn_b[j] = t[g_mir_act[j]];
    }
}

bool ch_load() {
    std::string meta = file_read("brains/od_b/meta.txt");
    if (meta.size() == 0 || meta_val(meta, "kind") != "od_b") return false;
    int64 chunks = std::stoll(meta_val(meta, "chunks"));
    int64 floats = std::stoll(meta_val(meta, "floats"));
    std::vector<std::string> ss = split(meta_val(meta, "sizes"), ",");
    std::vector<int64> sz;
    for (int64 i = 0; i < ss.size(); i++) sz.push_back(std::stoll(ss[i]));
    if (sz.size() < 3 || sz[0] != 225 || sz[sz.size() - 1] != 90) return false;
    std::vector<float32> w;
    w.resize(floats);
    uint64 dst = reinterpret_cast<uint64>(&w[0]);
    int64 total = 0;
    for (int64 i = 0; i < chunks; i++) {
        std::vector<uint8> b = file_read_bytes(std::format("brains/od_b/w{:02d}.bin", i));
        if (b.size() == 0 || total + b.size() > floats * 4) return false;
        memcpy(reinterpret_cast<void*>(dst + static_cast<uint64>(total)), reinterpret_cast<void*>(reinterpret_cast<uint64>(&b[0])), b.size());
        total += b.size();
    }
    if (total != floats * 4) return false;
    g_ch_w = w;
    g_ch_sz = sz;
    std::vector<float32> probe;
    for (int64 i = 0; i < 225; i++) probe.push_back(static_cast<float32>(static_cast<float64>((i * 37) % 101) / 50.0 - 1.0));
    nn_run(g_ch_w, g_ch_sz, probe, true, 0.0);
    int64 best = 0;
    for (int64 j = 1; j < 90; j++) if (g_nn_b[j] > g_nn_b[best]) best = j;
    if (best != std::stoll(meta_val(meta, "probe_best")) || abs(static_cast<float64>(g_nn_b[best]) - std::stod(meta_val(meta, "probe_logit"))) > 1e-3) return false;
    g_ch_ready = true;
    return true;
}

const std::string STYLE_FILE = "odyssey_style.txt";
std::vector<float64> g_st_n = {0.0, 0.0, 0.0, 0.0, 0.0, 0.0};
std::vector<float64> g_st_r = {0.0, 0.0, 0.0, 0.0, 0.0, 0.0};
bool g_st_loaded = false;
int64 g_st_sit = 2;
bool g_st_air = false;
V3 g_st_bv;
float64 g_st_bd = 9999.0;
int64 g_st_tk = -100000;
bool g_st_goal = false;

void style_load() {
    if (g_st_loaded) return;
    g_st_loaded = true;
    std::vector<std::string> v = split(file_read(STYLE_FILE), ",");
    if (v.size() < 12) {
        std::vector<float64> avg = {0.09, 0.20, -0.46, -0.36, 0.32, 0.54};
        for (int64 k = 0; k < 6; k++) { g_st_n[k] = 20.0; g_st_r[k] = avg[k] * 20.0; }
        return;
    }
    for (int64 k = 0; k < 6; k++) { g_st_n[k] = std::stod(v[k]); g_st_r[k] = std::stod(v[k + 6]); }
}
void style_score(float64 r, float64 weight) {
    int64 k = g_st_sit * 2 + (g_ch_on ? 1 : 0);
    if (g_st_n[k] >= 60.0) { g_st_n[k] = g_st_n[k] * 0.9; g_st_r[k] = g_st_r[k] * 0.9; }
    g_st_n[k] = g_st_n[k] + weight;
    g_st_r[k] = g_st_r[k] + r * weight;
    std::string out = "";
    for (int64 i = 0; i < 6; i++) out = out + std::format("{:.3f},", g_st_n[i]);
    for (int64 i = 0; i < 6; i++) out = out + std::format("{:.3f},", g_st_r[i]);
    file_write(STYLE_FILE, out);
}
bool style_best(int64 sit) {
    float64 a = g_st_n[sit * 2]; float64 b = g_st_n[sit * 2 + 1];
    if (a < 8.0 || b < 8.0) return b < a;
    float64 ln = log(a + b);
    return g_st_r[sit * 2 + 1] / b + 0.3 * sqrt(ln / b) > g_st_r[sit * 2] / a + 0.3 * sqrt(ln / a);
}
std::string style_line() {
    std::vector<std::string> nm = {"air", "defence", "attack"};
    std::string out = "";
    for (int64 s = 0; s < 3; s++) {
        float64 a = g_st_n[s * 2]; float64 b = g_st_n[s * 2 + 1];
        out = out + std::format("{}: {:+.2f} ({:.0f}) / {:+.2f} ({:.0f})   ", nm[s], a > 0.0 ? g_st_r[s * 2] / a : 0.0, a, b > 0.0 ? g_st_r[s * 2 + 1] / b : 0.0, b);
    }
    return out;
}
void style_goal(float64 ball_y, int64 team, int64 tk) {
    if (abs(ball_y) < 4000.0) { g_st_goal = false; return; }
    if (abs(ball_y) < 5200.0 || g_st_goal) return;
    g_st_goal = true;
    if (!g_ch_ready || tk - g_st_tk > 600) return;
    bool ours = (ball_y > 0.0) == (team != 1);
    style_score(ours ? 1.0 : -1.0, 3.0);
}

int64 ch_top() {
    int64 best = 0;
    for (int64 j = 1; j < 90; j++) if (g_nn_b[j] > g_nn_b[best]) best = j;
    return best;
}
bool ch_agree(int64 a, int64 b) {
    if (g_lut.size() != 720) return false;
    int64 x = a * 8; int64 y = b * 8;
    for (int64 k = 5; k < 8; k++) if ((g_lut[x + k] > 0.5) != (g_lut[y + k] > 0.5)) return false;
    return abs(g_lut[x] - g_lut[y]) <= 1.0 && abs(g_lut[x + 1] - g_lut[y + 1]) <= 1.0;
}

bool ch_pick(std::vector<float32>& o, int64 tk) {
    if (!g_ch_ready || !S("nn_mix")) { g_ch_on = false; nn_logits(o); return false; }
    style_load();
    bool fresh = tk - g_st_tk > 60 || tk < g_st_tk;
    g_st_tk = tk;
    float64 x = static_cast<float64>(o[72]) * 5000.0; float64 y = static_cast<float64>(o[73]) * 5000.0; float64 z = static_cast<float64>(o[74]) * 5000.0;
    float64 bd = sqrt(x * x + y * y + z * z);
    V3 bp = v3(static_cast<float64>(o[0]) * 5000.0, static_cast<float64>(o[1]) * 5000.0, static_cast<float64>(o[2]) * 5000.0);
    V3 bv = v3(static_cast<float64>(o[3]) * 2300.0, static_cast<float64>(o[4]) * 2300.0, static_cast<float64>(o[5]) * 2300.0);
    if (!fresh && min(bd, g_st_bd) < 260.0) {
        V3 dv = vsub(bv, g_st_bv); dv.z = dv.z + 650.0 * 8.0 / 120.0;
        if (vlen(dv) > 250.0) style_score(clamp(vdot(dv, vnorm(vsub(v3(0.0, 5120.0, 320.0), bp))) / 1500.0, -1.0, 1.0), 1.0);
    }
    g_st_bv = bv; g_st_bd = bd;

    bool ground = o[79] > 0.5f;
    bool takeoff = !fresh && !ground && !g_st_air && bp.z > 400.0 && bd < 2500.0;
    if (ground) g_st_air = false;
    if (takeoff) { g_st_air = true; g_st_sit = 0; }
    if (tk < g_ch_switch_tk) g_ch_switch_tk = -100000;
    bool calm = ground && !fresh && bd > 1000.0 && g_gal_applied[5] < 0.5 && g_gal_applied[7] < 0.5 && tk - g_ch_switch_tk >= 480;
    bool want = g_ch_on;
    if (calm) {
        int64 sit = bp.z > 400.0 && bd < 2500.0 ? 0 : (bp.y < 0.0 ? 1 : 2);
        if (sit != 0) g_st_sit = sit;
        want = (sit == 0 && bp.y > 0.0 && g_gal_self_boost > 35.0) || style_best(sit);
    }
    if (want != g_ch_on) {
        if (g_ch_on) ch_logits(o); else nn_logits(o);
        int64 ca = ch_top();
        if (want) ch_logits(o); else nn_logits(o);
        int64 na = ch_top();
        if (ch_agree(ca, na)) { g_ch_on = want; g_ch_switch_tk = tk; g_ch_switches++; return g_ch_on; }
    }
    if (g_ch_on) ch_logits(o);
    else nn_logits(o);
    return g_ch_on;
}

int64 g_gal_pending = -1;
int64 g_gal_apply_tick = 0;
int64 g_gal_last_tick = -1;

int64 g_nn_clock_src = 0;
int64 g_nn_resyncs = 0;
int64 nn_clock(int64 now) {
    int64 f = phys_frame();
    if (f > 0) { g_nn_clock_src = 1; return f; }
    g_nn_clock_src = 0;
    return now * 120 / 1000;
}

int64 g_nn_dec_tick = -1;
float64 g_sm_pi = 0.0; float64 g_sm_ya = 0.0; int64 g_sm_tk = -1;
bool g_nn_near_ball = false;
int64 g_nn_action = -1;
int64 g_nn_decisions = 0;
std::vector<float64> g_sd = {0.0, 0.0, 0.0, 0.0, 0.0};
int64 g_sd_seen = -1;
float64 nn_steady(Me& m, const Ctl& c) {
    bool ok = m.ground && !c.jump && !c.hb && valid_ptr(g_ge);
    if (ok) {
        uint64 ba = g_g.ru64(g_ge + GE_BALLS);
        uint64 b = valid_ptr(ba) && g_g.r32(g_ge + GE_BALLS + 8) > 0 ? g_g.ru64(ba) : 0;
        if (valid_ptr(b)) {
            float64 dx = g_g.rf32(b + RB_STATE + 0x10) - m.p.x; float64 dy = g_g.rf32(b + RB_STATE + 0x14) - m.p.y;
            float64 dz = g_g.rf32(b + RB_STATE + 0x18) - m.p.z;
            ok = sqrt(dx * dx + dy * dy + dz * dz) > 450.0;
        } else ok = false;
    }
    if (!ok) { for (int64 k = 0; k < 5; k++) g_sd[k] = 0.0; g_sd_seen = g_nn_decisions; return c.st; }
    if (g_sd_seen != g_nn_decisions) {
        g_sd_seen = g_nn_decisions;
        for (int64 k = 0; k < 4; k++) g_sd[k] = g_sd[k + 1];
    }
    g_sd[4] = c.st;
    float64 last = 0.0; float64 sum = 0.0; int64 flips = 0;
    for (int64 k = 0; k < 5; k++) {
        float64 v = g_sd[k];
        sum = sum + v;
        if (v != 0.0) { if (last != 0.0 && v != last) flips++; last = v; }
    }
    return flips >= 2 ? sum / 5.0 : c.st;
}

std::string nn_tick(Me& m, int64 now, Ctl& c) {
    c = ctl0();
    if (!g_nn_ready) return g_nn_busy ? "autopilot: loading brain" : "autopilot: no brain loaded";
    if (g_lut.size() != 720) nn_build_lut();
    bool gal = g_nn_kind == "od_a";
    int64 tk = nn_clock(now);
    bool due = g_nn_action < 0 || g_nn_dec_tick < 0 || tk < g_nn_dec_tick || tk - g_nn_dec_tick >= 8;
    if (due) {
        if (g_nn_dec_tick < 0 || tk < g_nn_dec_tick || tk - g_nn_dec_tick > 24) { g_nn_dec_tick = tk; g_nn_resyncs++; }
        else { while (tk - g_nn_dec_tick >= 8) g_nn_dec_tick = g_nn_dec_tick + 8; }
        std::vector<float32> o;
        if (gal) {
            float64 dt = g_gal_last_tick < 0 ? 8.0 / 120.0 : clamp(static_cast<float64>(tk - g_gal_last_tick) / 120.0, 0.0, 0.25);
            g_gal_last_tick = tk;
            if (!gal_build_obs(m, o, dt)) return "autopilot: state not readable";
            g_nn_obs = o;
            bool use_b = ch_pick(o, tk);
            bool mirrored = !use_b && S("nn_mavg") && !gal_is_kickoff(o);
            if (mirrored) nn_logits_mirrored(o);
            std::vector<bool> mk = gal_mask(g_gal_self_ground, g_gal_self_boost, g_gal_self_fj);
            bool landing_soon = !g_gal_self_ground && nn_roll_release(o, gv("nn_hold_land"), 0.0) == "landing";
            bool low = !g_gal_self_ground && gal_near_surface(o, gv("nn_hold_near"));
            std::string why_ball = g_gal_self_ground ? "" : nn_roll_release(o, gv("nn_hold_land"), gv("nn_hold_ball"));
            g_nn_near_ball = why_ball == "reset" || why_ball == "ball";
            float64 tb = S("nn_tiebreak") ? (mirrored ? 0.5 : 0.25) : 0.0;
            int64 act = nn_argmax_roll(mk, g_gal_self_ground, g_gal_applied[4], (use_b || landing_soon || low || g_nn_near_ball) ? 0.0 : tb);
            if (!g_gal_self_ground && !g_nn_near_ball && S("nn_aircalm")) act = nn_air_calm(mk, act, gv("nn_aircalm_m"));
            if (S("nn_hold")) act = nn_hold_roll(o, mk, act, g_gal_applied[4], gv("nn_hold_land"), gv("nn_hold_ball"));
            if (tm_live()) nn_note_confidence(mk, act);
            if (g_nn_action < 0) { g_nn_action = act; for (int64 k = 0; k < 8; k++) g_gal_applied[k] = g_lut[act * 8 + k]; }
            else { g_gal_pending = act; g_gal_apply_tick = g_nn_dec_tick + 7; }
        } else {
            if (!nn_build_obs(m, o)) return "autopilot: state not readable";
            g_nn_obs = o;
            g_nn_action = nn_forward(o);
            for (int64 k = 0; k < 8; k++) g_nn_prev[k] = g_lut[g_nn_action * 8 + k];
        }
        g_nn_decisions++;
    }
    if (gal && g_gal_pending >= 0 && (tk >= g_gal_apply_tick || tk < g_nn_dec_tick)) {
        g_nn_action = g_gal_pending;
        g_gal_pending = -1;
        for (int64 k = 0; k < 8; k++) g_gal_applied[k] = g_lut[g_nn_action * 8 + k];
    }
    int64 a = g_nn_action * 8;
    c.th = g_lut[a]; c.st = g_lut[a + 1]; c.pi = g_lut[a + 2]; c.ya = g_lut[a + 3]; c.ro = g_lut[a + 4];
    c.jump = g_lut[a + 5] > 0.5; c.boost = g_lut[a + 6] > 0.5; c.hb = g_lut[a + 7] > 0.5;
    if (gal && m.ground) c.ro = 0.0;
    float64 tau = gv("nn_smooth");
    if (gal && tau > 0.0 && !m.ground && !c.jump && !g_nn_near_ball && g_sm_tk >= 0 && tk >= g_sm_tk) {
        float64 k = 1.0 - exp(-static_cast<float64>(tk - g_sm_tk) / tau);
        g_sm_pi = g_sm_pi + (c.pi - g_sm_pi) * k; g_sm_ya = g_sm_ya + (c.ya - g_sm_ya) * k;
        c.pi = g_sm_pi; c.ya = g_sm_ya;
    } else { g_sm_pi = c.pi; g_sm_ya = c.ya; }
    g_sm_tk = tk;
    if (gal && S("nn_steady")) c.st = nn_steady(m, c);
    c.df = -c.pi; c.dr = clamp(c.ya + c.ro, -1.0, 1.0);
    return std::format("autopilot Odyssey_Model  #{}  {:.1f} ms", g_nn_action, g_nn_ms);
}

const uint64 PSC_PLAYERS = 0x60;

struct MmrEntry { std::string key; int64 playlist; float64 mu; float64 sigma; int64 tier; int64 div; int64 games; };
std::vector<uint64> g_mmr_objs;
std::vector<MmrEntry> g_mmr;
mutex g_mmr_m;
int64 g_mmr_t = 0;
int64 g_mmr_scan_t = -1000000;
std::string g_mmr_status = "not loaded";

void mmr_find_objects() {
    g_mmr_objs.clear();
    uint64 gn = g_g.ru64(g_base + RVA_GNAMES);
    uint64 go = g_g.ru64(g_base + RVA_GOBJECTS);
    int32 no = g_g.r32(g_base + RVA_GOBJECTS + 8);
    if (!valid_ptr(gn) || !valid_ptr(go) || no <= 0 || no > 2000000) return;
    std::vector<uint64> ob = g_g.read_pointer_array(go, no, 0);
    for (int64 i = 0; i < no; i++) {
        uint64 o = ob[i];
        if (!valid_ptr(o)) continue;
        uint64 c = g_g.ru64(o + O_CLASS);
        if (!valid_ptr(c)) continue;
        std::string cn = name_of(gn, g_g.r32(c + O_NAME));
        if (cn != "OnlineGameSkill_TA" && cn != "OnlineGameSkill_X") continue;
        if (name_of(gn, g_g.r32(o + O_NAME)).find("Default__") != std::string::npos) continue;
        g_mmr_objs.push_back(o);
    }
}

bool mmr_sane(uint64 r) {
    float64 mu = g_g.rf32(r); float64 sg = g_g.rf32(r + 4);
    int32 tier = g_g.r32(r + 8); int32 dv = g_g.r32(r + 0xC);
    return is_finite(mu) && is_finite(sg) && mu > -50.0 && mu < 200.0 && sg > 0.0 && sg < 20.0 && tier >= 0 && tier <= 30 && dv >= 0 && dv <= 4;
}

void mmr_service(int64 now) {
    if (now - g_mmr_t < 1500) return;
    g_mmr_t = now;
    if (g_mmr_objs.size() == 0 || now - g_mmr_scan_t > 30000) { mmr_find_objects(); g_mmr_scan_t = now; }
    std::vector<MmrEntry> out;
    for (int64 k = 0; k < g_mmr_objs.size(); k++) {
        uint64 ogs = g_mmr_objs[k];
        uint64 pl = g_g.ru64(ogs + OGS_PLAYLISTS); int32 npl = g_g.r32(ogs + OGS_PLAYLISTS + 8);
        if (!valid_ptr(pl) || npl <= 0 || npl > 128) continue;
        for (int64 p = 0; p < npl; p++) {
            uint64 cache = g_g.ru64(pl + static_cast<uint64>(p) * 8);
            if (!valid_ptr(cache)) continue;
            uint64 arr = g_g.ru64(cache + PSC_PLAYERS); int32 cnt = g_g.r32(cache + PSC_PLAYERS + 8);
            if (!valid_ptr(arr) || cnt <= 0 || cnt > 256) continue;
            uint64 stride = 0x88;
            if (cnt > 1 && !mmr_sane(arr + 0x88) && mmr_sane(arr + 0x84)) stride = 0x84;
            for (int64 e = 0; e < cnt; e++) {
                uint64 r = arr + static_cast<uint64>(e) * stride;
                if (!mmr_sane(r)) continue;
                MmrEntry m;
                m.key = uid_key(r + 0x28);
                if (m.key.size() == 0) continue;
                m.playlist = p; m.mu = g_g.rf32(r); m.sigma = g_g.rf32(r + 4);
                m.tier = g_g.r32(r + 8); m.div = g_g.r32(r + 0xC); m.games = g_g.r32(r + 0x10);
                out.push_back(m);
            }
        }
    }
    g_mmr_m.lock();
    g_mmr = out;
    g_mmr_m.unlock();
    g_mmr_status = std::format("{} ratings from {} skill caches", out.size(), g_mmr_objs.size());
}

bool mmr_lookup(const std::string& key, int64 playlist, MmrEntry& out) {
    bool ok = false;
    g_mmr_m.lock();
    for (int64 i = 0; i < g_mmr.size(); i++) {
        if (g_mmr[i].playlist != playlist || g_mmr[i].key != key) continue;
        if (!ok || g_mmr[i].games > out.games) { out = g_mmr[i]; ok = true; }
    }
    g_mmr_m.unlock();
    return ok;
}

float64 mmr_value(MmrEntry& m) { return m.mu * 20.0 + 100.0; }

std::string rank_name(int64 tier, int64 div) {
    std::vector<std::string> t = {"Unranked", "Bronze I", "Bronze II", "Bronze III", "Silver I", "Silver II", "Silver III",
        "Gold I", "Gold II", "Gold III", "Platinum I", "Platinum II", "Platinum III", "Diamond I", "Diamond II", "Diamond III",
        "Champion I", "Champion II", "Champion III", "Grand Champion I", "Grand Champion II", "Grand Champion III", "Supersonic Legend"};
    if (tier < 0 || tier >= t.size()) return "?";
    if (tier == 0 || tier == 22) return t[tier];
    return t[tier] + std::format(" Div {}", div + 1);
}
std::string rank_short(int64 tier, int64 div) {
    std::vector<std::string> t = {"UR", "B1", "B2", "B3", "S1", "S2", "S3", "G1", "G2", "G3", "P1", "P2", "P3", "D1", "D2", "D3",
        "C1", "C2", "C3", "GC1", "GC2", "GC3", "SSL"};
    if (tier < 0 || tier >= t.size()) return "?";
    if (tier == 0 || tier == 22) return t[tier];
    return t[tier] + std::format(" d{}", div + 1);
}

int64 mmr_playlist() {
    int64 b = 0; int64 o = 0;
    for (int64 i = 0; i < g_cars.size(); i++) { if (g_cars[i].team == 0) b++; else o++; }
    int64 n = b > o ? b : o;
    if (n <= 1) return 10;
    if (n == 2) return 11;
    return 13;
}
std::string playlist_name(int64 p) {
    if (p == 10) return "Ranked Duel";
    if (p == 11) return "Ranked Doubles";
    if (p == 13) return "Ranked Standard";
    return std::format("Playlist {}", p);
}

std::string g_nn_failed = "";
void nn_service() {
    if (!S("nn_on") || g_nn_busy) return;
    if (g_nn_list.size() == 0) nn_scan_brains();
    if (g_nn_list.size() == 0) { g_nn_status = "no brains in rl/brains"; return; }
    std::string want = "od_a";
    bool have = false;
    for (int64 i = 0; i < g_nn_list.size(); i++) if (g_nn_list[i] == want) have = true;
    if (!have) { g_nn_status = "Odyssey_Model missing"; return; }
    if (g_nn_loaded == want && g_nn_ready) {
        if (!g_ch_ready && !g_ch_failed) { g_nn_busy = true; g_ch_failed = !ch_load(); g_nn_busy = false; }
        if (!g_rp_ready && !g_rp_failed) { g_nn_busy = true; g_rp_failed = !rp_load(); g_nn_busy = false; }
        return;
    }
    if (g_nn_failed == want) return;
    if (!nn_load(want)) { g_nn_failed = want; g_nn_status = "failed " + want + ": " + g_nn_status; }
    else g_nn_failed = "";
}

std::string BRAIN_URL = "https://raw.githubusercontent.com/CRiticall22/odyssey/main/brains/";
const std::string BRAIN_DIR = "brains/";
std::vector<std::string> g_bf_files = {"od_a/w00.bin", "od_a/w01.bin", "od_a/w02.bin", "od_a/w03.bin", "od_a/w04.bin", "od_a/w05.bin", "od_a/meta.txt", "od_b/w00.bin", "od_b/w01.bin", "od_b/w02.bin", "od_b/w03.bin", "od_b/meta.txt", "od_c/w00.bin", "od_c/w01.bin", "od_c/meta.txt"};
std::vector<int64> g_bf_size = {4194304, 4194304, 4194304, 4194304, 4194304, 1499496, 154, 4194304, 4194304, 4194304, 2702568, 150, 4194304, 24656, 132};
std::vector<std::string> g_bf_hash = {"821b3753fcfba12a", "bf6746fe800d2ba3", "c4b1ed10a3c6fd25", "3cd4c72107f51723", "35e7275d18789d5c", "0d7457bfc89af17a", "431a3fdb6e512bfb", "5abcdc309d7b2ba1", "8928022aba42b3cc", "a004edc62dee5010", "18f945c86396ca23", "929e5ab71be55183", "6a13a31e583accd1", "ada23b2a0b0c20f1", "bde30e7c05ff87af"};
const int64 BF_CORE = 7;

std::string g_bf_status = "";
int64 g_bf_routine = -1;
bool g_bf_done = false;
int64 g_bf_retry_t = 0;

uint64 bf_fnv(const std::vector<uint8>& v) {
    uint64 h = (static_cast<uint64>(0xcbf29ce4) << 32) | static_cast<uint64>(0x84222325);
    uint64 p = static_cast<uint64>(0x100000001b3);
    for (int64 i = 0; i < v.size(); i++) h = (h ^ static_cast<uint64>(v[i])) * p;
    return h;
}

bool bf_have(int64 i) {
    return file_size(BRAIN_DIR + g_bf_files[i]) == g_bf_size[i];
}

bool bf_complete(int64 n) {
    for (int64 i = 0; i < n; i++) if (!bf_have(i)) return false;
    return true;
}

std::string bf_get(int64 i) {
    std::string name = g_bf_files[i];
    http_response_t r = http_get(BRAIN_URL + name, 120000);
    if (r.status == 0) return "no connection (allow network access for this script in Perception)";
    if (!r.ok()) return std::format("{} returned HTTP {}", name, r.status);
    int64 n = r.body.size();
    if (n != g_bf_size[i]) return std::format("{} is {} bytes, expected {}", name, n, g_bf_size[i]);
    std::vector<uint8> v;
    v.resize(n);
    for (int64 k = 0; k < n; k++) v[k] = static_cast<uint8>(r.body[k]);
    std::string h = std::format("{:016x}", bf_fnv(v));
    if (h != g_bf_hash[i]) return name + " failed its checksum";
    create_directories(BRAIN_DIR + name.substr(0, name.find("/")));
    if (!file_write_bytes(BRAIN_DIR + name, v)) return "could not write " + BRAIN_DIR + name;
    return "";
}

bool bf_fetch(int64 n) {
    for (int64 i = 0; i < n; i++) {
        if (bf_have(i)) continue;
        g_bf_status = std::format("downloading Odyssey_Model  {}/{}", i + 1, n);
        std::string err = bf_get(i);
        if (err.size() > 0) { g_bf_status = "brain download failed: " + err + ". Retrying in 30 s."; return false; }
    }
    return true;
}

bool g_bf_core = false;
void brain_fetch_routine(int64 data) {
    if (g_bf_done) { sleep_us(500000); return; }
    int64 now = get_tickcount64();
    if (now < g_bf_retry_t) { sleep_us(200000); return; }
    bool ok = false;
    try {
        if (!g_bf_core) {
            g_bf_core = bf_complete(BF_CORE) || bf_fetch(BF_CORE);
            if (g_bf_core) { nn_scan_brains(); g_nn_failed = ""; println("[odyssey] Odyssey_Model ready"); }
        }
        ok = g_bf_core && (bf_complete(g_bf_files.size()) || bf_fetch(g_bf_files.size()));
    } catch (...) { g_bf_status = "brain download failed: exception. Retrying in 30 s."; }
    if (!ok) { g_bf_retry_t = now + 30000; return; }
    g_bf_status = "";
    g_ch_failed = false; g_rp_failed = false;
    g_bf_done = true;
}

const int64 ASV_BOOL = 5;
std::vector<std::string> MX_COL = {"bShowDevSettingsTab", "bAprilFoolsRankedIcons", "bAprilFoolsPlaylistImages"};
std::vector<std::string> MX_KEY = {"mx_dev", "mx_veg", "mx_pig"};
std::vector<int64> g_mx_idx = {-1, -1, -1};
std::vector<int64> g_mx_orig = {-1, -1, -1};
uint64 g_mx_store = 0;
int64 g_mx_table = -1;
int64 g_mx_t = 0;
int64 g_mx_scan_t = -100000;
std::string g_mx_status = "";

uint64 mx_vals() {
    if (!valid_ptr(g_mx_store) || g_mx_table < 0) return 0;
    uint64 gn = g_g.ru64(g_base + RVA_GNAMES);
    if (name_of(gn, g_g.r32(g_g.ru64(g_mx_store + O_CLASS) + O_NAME)) != "GFxDataStore_X") return 0;
    if (g_mx_table >= g_g.r32(g_mx_store + DS_TABLES + 8)) return 0;
    uint64 T = g_g.ru64(g_mx_store + DS_TABLES) + static_cast<uint64>(g_mx_table) * 0x80;
    if (name_of(gn, g_g.r32(T)) != "UIConfig" || g_g.r32(T + 0x20) < 1) return 0;
    uint64 v = g_g.ru64(g_g.ru64(T + 0x18));
    return valid_ptr(v) ? v : 0;
}

bool mx_find() {
    g_mx_store = 0; g_mx_table = -1;
    uint64 gn = g_g.ru64(g_base + RVA_GNAMES);
    uint64 go = g_g.ru64(g_base + RVA_GOBJECTS);
    int32 no = g_g.r32(g_base + RVA_GOBJECTS + 8);
    if (!valid_ptr(gn) || !valid_ptr(go) || no <= 0 || no > 2000000) return false;
    std::vector<uint64> ob = g_g.read_pointer_array(go, no, 0);
    std::unordered_map<uint64, bool> is_store;
    for (int64 i = 0; i < no; i++) {
        uint64 o = ob[i];
        if (!valid_ptr(o)) continue;
        uint64 c = g_g.ru64(o + O_CLASS);
        if (!is_store.contains(c)) is_store[c] = name_of(gn, g_g.r32(c + O_NAME)) == "GFxDataStore_X";
        if (!is_store[c]) continue;
        int32 nt = g_g.r32(o + DS_TABLES + 8);
        if (nt <= 0 || nt > 2000) continue;
        uint64 tb = g_g.ru64(o + DS_TABLES);
        for (int64 t = 0; t < nt; t++) {
            uint64 T = tb + static_cast<uint64>(t) * 0x80;
            if (name_of(gn, g_g.r32(T)) != "UIConfig") continue;
            uint64 cols = g_g.ru64(T + 8);
            int32 nc = g_g.r32(T + 0x10);
            for (int64 k = 0; k < MX_COL.size(); k++) {
                g_mx_idx[k] = -1;
                for (int64 j = 0; j < nc && j < 256; j++) {
                    if (g_g.ru8(cols + static_cast<uint64>(j) * 0xC) != ASV_BOOL) continue;
                    if (name_of(gn, g_g.r32(cols + static_cast<uint64>(j) * 0xC + 4)) == MX_COL[k]) { g_mx_idx[k] = j; break; }
                }
            }
            g_mx_store = o; g_mx_table = t;
            return true;
        }
    }
    return false;
}

void mx_set(uint64 vals, int64 k, bool on) {
    uint64 a = vals + static_cast<uint64>(g_mx_idx[k]) * 0x28;
    if (g_g.ru8(a) != ASV_BOOL) return;
    uint32 v = g_g.ru32(a + 4);
    bool cur = (v & 1) != 0;
    if (cur != on) wsu32(a + 4, on ? (v | 1) : (v & 0xFFFFFFFE));
}

void mx_service(int64 now) {
    if (now - g_mx_t < 1000) return;
    g_mx_t = now;
    bool any = false;
    for (int64 k = 0; k < MX_KEY.size(); k++) if (S(MX_KEY[k]) || g_mx_orig[k] >= 0) any = true;
    if (!any) { g_mx_status = ""; return; }
    uint64 vals = mx_vals();
    if (vals == 0) {
        if (now - g_mx_scan_t < 10000) return;
        g_mx_scan_t = now;
        for (int64 k = 0; k < g_mx_orig.size(); k++) g_mx_orig[k] = -1;
        if (!mx_find()) { g_mx_status = "menu data not found yet"; return; }
        vals = mx_vals();
        if (vals == 0) { g_mx_status = "menu data not ready"; return; }
    }
    int64 live = 0;
    for (int64 k = 0; k < MX_KEY.size(); k++) {
        if (g_mx_idx[k] < 0) continue;
        uint64 a = vals + static_cast<uint64>(g_mx_idx[k]) * 0x28;
        bool cur = (g_g.ru32(a + 4) & 1) != 0;
        if (S(MX_KEY[k])) {
            if (g_mx_orig[k] < 0) g_mx_orig[k] = cur ? 1 : 0;
            mx_set(vals, k, true);
            live++;
        } else if (g_mx_orig[k] >= 0) {
            mx_set(vals, k, g_mx_orig[k] == 1);
            g_mx_orig[k] = -1;
        }
    }
    g_mx_status = live > 0 ? std::format("{} active, reopen the menu page to see it", live) : "";
}

void mx_restore() {
    uint64 vals = mx_vals();
    if (vals == 0) return;
    for (int64 k = 0; k < MX_KEY.size(); k++) {
        if (g_mx_idx[k] < 0 || g_mx_orig[k] < 0) continue;
        mx_set(vals, k, g_mx_orig[k] == 1);
        g_mx_orig[k] = -1;
    }
}

std::vector<uint64> MC_LIM = {0x6f0, 0x6fc, 0x708, 0x714};
std::vector<uint64> MC_VAL = {0x0, 0x4, 0x8, 0xc};
std::vector<std::string> MC_KEY = {"mc_fov", "mc_height", "mc_angle", "mc_dist"};
std::vector<float64> MC_WIDE_LO = {30.0, 0.0, -89.0, 50.0};
std::vector<float64> MC_WIDE_HI = {170.0, 2000.0, 89.0, 3000.0};
uint64 g_mc_cam = 0;
uint64 g_mc_csa = 0;
std::vector<float64> g_mc_orig_val = {0.0, 0.0, 0.0, 0.0};
std::vector<float64> g_mc_orig_lo = {0.0, 0.0, 0.0, 0.0};
std::vector<float64> g_mc_orig_hi = {0.0, 0.0, 0.0, 0.0};
bool g_mc_saved = false;
int64 g_mc_t = 0;

void mc_restore() {
    if (!g_mc_saved) return;
    if (valid_ptr(g_mc_cam) && valid_ptr(g_mc_csa) && g_g.ru64(g_mc_cam + HM_CAM_CSA) == g_mc_csa) {
        for (int64 i = 0; i < 4; i++) {
            wsf32(g_mc_csa + CSA_PROFILE + MC_VAL[i], static_cast<float32>(g_mc_orig_val[i]));
            wsf32(g_mc_cam + MC_LIM[i], static_cast<float32>(g_mc_orig_lo[i]));
            wsf32(g_mc_cam + MC_LIM[i] + 4, static_cast<float32>(g_mc_orig_hi[i]));
        }
    }
    g_mc_saved = false; g_mc_cam = 0; g_mc_csa = 0;
}

void mc_service(int64 now) {
    if (now - g_mc_t < 250) return;
    g_mc_t = now;
    if (!S("mc_on")) { mc_restore(); return; }
    uint64 cam = g_cam;
    if (!valid_ptr(cam)) return;
    uint64 csa = g_g.ru64(cam + HM_CAM_CSA);
    if (!valid_ptr(csa)) return;
    if (g_mc_saved && (cam != g_mc_cam || csa != g_mc_csa)) { g_mc_saved = false; }
    if (!g_mc_saved) {
        for (int64 i = 0; i < 4; i++) {
            g_mc_orig_val[i] = g_g.rf32(csa + CSA_PROFILE + MC_VAL[i]);
            g_mc_orig_lo[i] = g_g.rf32(cam + MC_LIM[i]);
            g_mc_orig_hi[i] = g_g.rf32(cam + MC_LIM[i] + 4);
        }
        if (g_mc_orig_hi[0] < 1.0 || g_mc_orig_hi[0] > 179.0) return;
        g_mc_cam = cam; g_mc_csa = csa; g_mc_saved = true;
    }
    for (int64 i = 0; i < 4; i++) {
        wsf32(cam + MC_LIM[i], static_cast<float32>(MC_WIDE_LO[i]));
        wsf32(cam + MC_LIM[i] + 4, static_cast<float32>(MC_WIDE_HI[i]));
        float64 want = clamp(gv(MC_KEY[i]), MC_WIDE_LO[i], MC_WIDE_HI[i]);
        if (abs(g_g.rf32(csa + CSA_PROFILE + MC_VAL[i]) - want) > 0.01) wsf32(csa + CSA_PROFILE + MC_VAL[i], static_cast<float32>(want));
    }
}

const uint32 WI_PLAYERSONLY = 0x200;
uint64 g_fp_wi = 0;
uint64 g_fp_ball = 0;
uint64 g_fp_car = 0;
bool g_fp_speed_set = false;
bool g_fp_bg_set = false;
bool g_fp_cg_set = false;
bool g_fp_frozen = false;
bool g_fp_freeze_on = false;
bool g_fp_prev_fk = false;
int64 g_fp_t = 0;
std::string g_fp_status = "";
std::unordered_map<uint64, bool> g_fp_is_fpcar;

void fp_release() {
    if (valid_ptr(g_fp_wi)) {
        if (g_fp_speed_set) wsf32(g_fp_wi + WI_TIMEDIL, 1.0f);
        if (g_fp_frozen) wsu32(g_fp_wi + WI_FLAGS, g_g.ru32(g_fp_wi + WI_FLAGS) & ~WI_PLAYERSONLY);
    }
    if (g_fp_bg_set && valid_ptr(g_fp_ball)) wsf32(g_fp_ball + PAWN_GRAVSCALE, 1.0f);
    if (g_fp_cg_set && valid_ptr(g_fp_car)) wsf32(g_fp_car + PAWN_GRAVSCALE, 1.0f);
    g_fp_speed_set = false; g_fp_bg_set = false; g_fp_cg_set = false; g_fp_frozen = false; g_fp_freeze_on = false;
    g_fp_wi = 0; g_fp_ball = 0; g_fp_car = 0;
}

bool fp_in_freeplay() {
    if (!valid_ptr(g_car) || !valid_ptr(g_ge)) return false;
    uint64 c = g_g.ru64(g_car + O_CLASS);
    if (!g_fp_is_fpcar.contains(c)) g_fp_is_fpcar[c] = name_of(g_g.ru64(g_base + RVA_GNAMES), g_g.r32(c + O_NAME)) == "Car_Freeplay_TA";
    if (!g_fp_is_fpcar[c]) return false;
    uint64 wi = g_g.ru64(g_car + ACT_WORLDINFO);
    return valid_ptr(wi) && g_g.ru8(wi + WI_NETMODE) == 0;
}

void fp_service(int64 now) {
    if (now - g_fp_t < 30) return;
    g_fp_t = now;
    bool want = S("fp_speed") || S("fp_bgrav") || S("fp_cgrav") || S("fp_freeze");
    bool fk = false;
    int64 kc = static_cast<int64>(gv("fp_freeze_key"));
    if (S("fp_freeze") && kc > 0) fk = key_raw_down(kc);
    bool edge = fk && !g_fp_prev_fk;
    g_fp_prev_fk = fk;
    if (!want) { fp_release(); g_fp_status = ""; return; }
    if (!fp_in_freeplay()) { fp_release(); g_fp_status = "free play only, waiting for free play"; return; }
    uint64 wi = g_g.ru64(g_car + ACT_WORLDINFO);
    uint64 ball = 0;
    if (g_g.r32(g_ge + GE_BALLS + 8) > 0) ball = g_g.ru64(g_g.ru64(g_ge + GE_BALLS));
    if (wi != g_fp_wi || g_car != g_fp_car || ball != g_fp_ball) { fp_release(); g_fp_wi = wi; g_fp_car = g_car; g_fp_ball = ball; }

    if (S("fp_speed")) {
        bool hold = static_cast<int64>(gv("fp_speed_key")) > 0;
        bool active = !hold || key_raw_down(static_cast<int64>(gv("fp_speed_key")));
        float32 sp = static_cast<float32>(active ? clamp(gv("fp_speed_v"), 0.05, 3.0) : 1.0);
        if (abs(g_g.rf32(wi + WI_TIMEDIL) - sp) > 0.001) wsf32(wi + WI_TIMEDIL, sp);
        g_fp_speed_set = true;
    } else if (g_fp_speed_set) { wsf32(wi + WI_TIMEDIL, 1.0f); g_fp_speed_set = false; }

    if (S("fp_bgrav") && valid_ptr(ball)) {
        float32 g = static_cast<float32>(clamp(gv("fp_bgrav_v"), -2.0, 5.0));
        if (abs(g_g.rf32(ball + PAWN_GRAVSCALE) - g) > 0.001) wsf32(ball + PAWN_GRAVSCALE, g);
        g_fp_bg_set = true;
    } else if (g_fp_bg_set) { if (valid_ptr(ball)) wsf32(ball + PAWN_GRAVSCALE, 1.0f); g_fp_bg_set = false; }

    if (S("fp_cgrav")) {
        float32 g = static_cast<float32>(clamp(gv("fp_cgrav_v"), -2.0, 5.0));
        if (abs(g_g.rf32(g_car + PAWN_GRAVSCALE) - g) > 0.001) wsf32(g_car + PAWN_GRAVSCALE, g);
        g_fp_cg_set = true;
    } else if (g_fp_cg_set) { wsf32(g_car + PAWN_GRAVSCALE, 1.0f); g_fp_cg_set = false; }

    if (S("fp_freeze")) {
        if (edge) g_fp_freeze_on = !g_fp_freeze_on;
    } else g_fp_freeze_on = false;
    uint32 fl = g_g.ru32(wi + WI_FLAGS);
    bool is_frozen = (fl & WI_PLAYERSONLY) != 0;
    if (g_fp_freeze_on && !is_frozen) { wsu32(wi + WI_FLAGS, fl | WI_PLAYERSONLY); g_fp_frozen = true; }
    if (!g_fp_freeze_on && g_fp_frozen) { wsu32(wi + WI_FLAGS, fl & ~WI_PLAYERSONLY); g_fp_frozen = false; }
    g_fp_status = g_fp_freeze_on ? "world frozen" : "active in free play";
}

int64 g_st_tbl = -1;
int64 g_st_col = -1;
int64 g_st_t = 0;
bool g_in_main_menu = false;

bool mx_store_ok() {
    if (!valid_ptr(g_mx_store)) return false;
    uint64 gn = g_g.ru64(g_base + RVA_GNAMES);
    return name_of(gn, g_g.r32(g_g.ru64(g_mx_store + O_CLASS) + O_NAME)) == "GFxDataStore_X";
}

void st_service(int64 now) {
    if (now - g_st_t < 250) return;
    g_st_t = now;
    if (valid_ptr(g_ge)) { g_in_main_menu = false; return; }
    if (!mx_store_ok()) {
        g_in_main_menu = false;
        if (now - g_mx_scan_t < 5000) return;
        g_mx_scan_t = now;
        if (!mx_find()) return;
        g_st_tbl = -1;
    }
    uint64 gn = g_g.ru64(g_base + RVA_GNAMES);
    int32 nt = g_g.r32(g_mx_store + DS_TABLES + 8);
    uint64 tb = g_g.ru64(g_mx_store + DS_TABLES);
    if (g_st_tbl < 0 || g_st_tbl >= nt || name_of(gn, g_g.r32(tb + static_cast<uint64>(g_st_tbl) * 0x80)) != "MenuSequence") {
        g_st_tbl = -1; g_st_col = -1;
        for (int64 t = 0; t < nt && t < 2000; t++) {
            uint64 T = tb + static_cast<uint64>(t) * 0x80;
            if (name_of(gn, g_g.r32(T)) != "MenuSequence") continue;
            uint64 cols = g_g.ru64(T + 8);
            int32 nc = g_g.r32(T + 0x10);
            for (int64 k = 0; k < nc && k < 64; k++) if (name_of(gn, g_g.r32(cols + static_cast<uint64>(k) * 0xC + 4)) == "bInMainMenu") g_st_col = k;
            g_st_tbl = t;
            break;
        }
    }
    if (g_st_tbl < 0 || g_st_col < 0) { g_in_main_menu = false; return; }
    uint64 T = tb + static_cast<uint64>(g_st_tbl) * 0x80;
    if (g_g.r32(T + 0x20) < 1) { g_in_main_menu = false; return; }
    uint64 v = g_g.ru64(g_g.ru64(T + 0x18)) + static_cast<uint64>(g_st_col) * 0x28;
    g_in_main_menu = g_g.ru8(v) == ASV_BOOL && (g_g.ru32(v + 4) & 1) != 0;
}

const uint32 PGS_AUTOSKIP = 0x800;
const uint32 PRI_AUTOSKIP = 0x2000000;
uint64 g_as_save = 0;
int64 g_as_orig = -1;
uint64 g_as_pri = 0;
int64 g_as_pri_orig = -1;
int64 g_as_t = 0;
int64 g_as_scan_t = -100000;
std::string g_as_status = "";

bool as_save_ok() {
    if (!valid_ptr(g_as_save)) return false;
    uint64 gn = g_g.ru64(g_base + RVA_GNAMES);
    return name_of(gn, g_g.r32(g_g.ru64(g_as_save + O_CLASS) + O_NAME)) == "ProfileGameplaySave_TA";
}

bool as_find() {
    g_as_save = 0;
    uint64 gn = g_g.ru64(g_base + RVA_GNAMES);
    uint64 go = g_g.ru64(g_base + RVA_GOBJECTS);
    int32 no = g_g.r32(g_base + RVA_GOBJECTS + 8);
    if (!valid_ptr(gn) || !valid_ptr(go) || no <= 0 || no > 2000000) return false;
    std::vector<uint64> ob = g_g.read_pointer_array(go, no, 0);
    std::unordered_map<uint64, bool> is_save;
    for (int64 i = 0; i < no; i++) {
        uint64 o = ob[i];
        if (!valid_ptr(o)) continue;
        uint64 c = g_g.ru64(o + O_CLASS);
        if (!is_save.contains(c)) is_save[c] = name_of(gn, g_g.r32(c + O_NAME)) == "ProfileGameplaySave_TA";
        if (!is_save[c]) continue;
        if (name_of(gn, g_g.r32(o + O_NAME)).find("Default__") == 0) continue;
        g_as_save = o;
        return true;
    }
    return false;
}

void as_set_save(bool on) {
    uint32 f = g_g.ru32(g_as_save + PGS_FLAGS);
    bool cur = (f & PGS_AUTOSKIP) != 0;
    if (cur != on) wsu32(g_as_save + PGS_FLAGS, on ? (f | PGS_AUTOSKIP) : (f & ~PGS_AUTOSKIP));
}

uint64 as_my_pri() {
    if (!valid_ptr(g_pc)) return 0;
    uint64 p = g_g.ru64(g_pc + CTRL_PRI);
    return valid_ptr(p) ? p : 0;
}

void as_restore() {
    if (g_as_orig >= 0 && as_save_ok()) as_set_save(g_as_orig == 1);
    g_as_orig = -1;
    if (g_as_pri_orig >= 0 && valid_ptr(g_as_pri) && as_my_pri() == g_as_pri) {
        uint32 pf = g_g.ru32(g_as_pri + PRI_FLAGS);
        wsu32(g_as_pri + PRI_FLAGS, g_as_pri_orig == 1 ? (pf | PRI_AUTOSKIP) : (pf & ~PRI_AUTOSKIP));
    }
    g_as_pri_orig = -1; g_as_pri = 0;
}

int64 g_as_press_t = 0;
int64 g_as_live_t = 0;
std::string g_as_last_state = "";
std::string g_as_seen = "";
void as_press(int64 now) {}

void as_service(int64 now) {
    if (now - g_as_t < 100) return;
    g_as_t = now;
    if (!S("mx_skip")) {
        if (g_as_orig >= 0 || g_as_pri_orig >= 0) as_restore();
        g_as_status = "";
        return;
    }
    if (!as_save_ok()) {
        g_as_orig = -1;
        if (now - g_as_scan_t < 10000) { g_as_status = "looking for your game settings"; return; }
        g_as_scan_t = now;
        if (!as_find()) { g_as_status = "game settings not found yet"; return; }
    }
    if (g_as_orig < 0) g_as_orig = (g_g.ru32(g_as_save + PGS_FLAGS) & PGS_AUTOSKIP) != 0 ? 1 : 0;
    as_set_save(true);
    uint64 pri = as_my_pri();
    if (!valid_ptr(g_ge) || pri == 0) { g_as_status = "on — waiting for a match"; return; }
    uint32 pf = g_g.ru32(pri + PRI_FLAGS);
    if (pri != g_as_pri) { g_as_pri = pri; g_as_pri_orig = (pf & PRI_AUTOSKIP) != 0 ? 1 : 0; }
    if ((pf & PRI_AUTOSKIP) == 0) wsu32(pri + PRI_FLAGS, pf | PRI_AUTOSKIP);
    g_as_status = "on — voting skip every replay";
}

std::string g_force_key = "";
bool key_held(const std::string& k) {
    if (g_force_key.size() > 0) return g_force_key == k;
    int64 v = static_cast<int64>(gv(k));
    return v > 0 && key_raw_down(v);
}
bool g_prev_sf = false;
bool g_prev_hf = false;
bool g_nn_prev_key = false;
bool g_nn_toggled = false;
bool g_prev_dj = false;
int64 g_reset_t = -100000;
int64 g_reset_count = 0;
int64 g_last_kind = -1;

int64 g_ko_phase = 0;
int64 g_ko_t0 = 0;
float64 g_ko_side = 1.0;
int64 g_ko_jump = 54; int64 g_ko_hold = 4; float64 g_ko_aim = 300.0;
std::vector<float64> KO_PADS = {0.0, -4240.0, -1792.0, -4184.0, 1792.0, -4184.0, -940.0, -3308.0, 940.0, -3308.0, 0.0, -2816.0, -1788.0, -2300.0, 1788.0, -2300.0};
V3 g_ko_pad = v3(0.0, 0.0, 0.0); bool g_ko_pad_on = false;
int64 g_ko_jump_ovr = -1; float64 g_ko_aim_ovr = -1.0;
int64 g_ko_f5 = 0; int64 g_ko_f5f = 0;
int64 g_ko_sub = 0;
int64 g_ko_sf = 0;
std::string g_ko_kind = "";
std::string g_ko_last = "";
int64 g_ko_count = 0;
int32 g_ko_active_idx = -1;
bool ko_state_active() {
    if (!valid_ptr(g_ge)) return false;
    int32 idx = g_g.r32(g_ge + GE_STATE_NAME);
    if (idx == g_ko_active_idx) return true;
    if (idx > 0 && g_ko_active_idx < 0 && name_of(g_g.ru64(g_base + RVA_GNAMES), idx) == "Active") { g_ko_active_idx = idx; return true; }
    return false;
}
bool ko_ball_centre() {
    uint64 ba = g_g.ru64(g_ge + GE_BALLS);
    if (!valid_ptr(ba) || g_g.r32(g_ge + GE_BALLS + 8) <= 0) return false;
    uint64 b = g_g.ru64(ba);
    if (!valid_ptr(b)) return false;
    RBS r = g_g.__rvm<RBS>(b + RB_STATE);
    return abs(r.px) < 50.0 && abs(r.py) < 50.0 && sqrt(r.vx * r.vx + r.vy * r.vy + r.vz * r.vz) < 10.0;
}
bool ko_is_taker(Me& m) {
    uint64 ca = g_g.ru64(g_ge + GE_CARS);
    int32 cn = g_g.r32(g_ge + GE_CARS + 8);
    float64 mine = round(sqrt(m.p.x * m.p.x + m.p.y * m.p.y));
    bool my_left = m.team == 1 ? m.p.x > 0.0 : m.p.x < 0.0;
    for (int64 i = 0; i < cn && i < 16; i++) {
        uint64 c = g_g.ru64(ca + static_cast<uint64>(i) * 8);
        if (!valid_ptr(c) || c == g_car || car_team(c) != m.team) continue;
        RBS r = g_g.__rvm<RBS>(c + RB_STATE);
        float64 d = round(sqrt(r.px * r.px + r.py * r.py));
        bool left = m.team == 1 ? r.px > 0.0 : r.px < 0.0;
        if (d < mine - 10.0 || (abs(d - mine) <= 10.0 && left && !my_left)) return false;
    }
    return true;
}
bool ko_tick(Me& m, Ctl& c, std::string& st) {
    if (!valid_ptr(g_ge)) { g_ko_phase = 0; return false; }
    bool centre = ko_ball_centre();
    if (g_ko_phase == 2) { if (!centre) g_ko_phase = 0; return false; }
    int64 f = phys_frame();
    if (g_ko_phase == 0) {
        if (!centre || !ko_state_active() || !m.ground) return false;
        if (!ko_is_taker(m)) { g_ko_phase = 2; return false; }
        g_ko_phase = 1; g_ko_t0 = f; g_ko_count++; g_ko_sub = 0; g_ko_f5 = 0;
        float64 ax = abs(m.p.x);
        bool right = m.team == 1 ? m.p.x > 0.0 : m.p.x < 0.0;
        if (ax > 1000.0) { g_ko_kind = "diagonal"; g_ko_jump = 54; }
        else if (ax > 100.0) { g_ko_kind = "off-centre"; g_ko_jump = 72; }
        else { g_ko_kind = "back"; g_ko_jump = 54; }
        g_ko_hold = 4;
        g_ko_aim = g_ko_kind == "back" ? 950.0 : (g_ko_kind == "diagonal" ? 700.0 : 740.0);
        if (g_ko_jump_ovr >= 0) g_ko_jump = g_ko_jump_ovr;
        if (g_ko_aim_ovr >= 0.0) g_ko_aim = g_ko_aim_ovr;
        g_ko_side = (g_ko_kind == "back" || right) ? 1.0 : -1.0;
        g_ko_pad_on = false;
        if (S("ko_pad")) {
            float64 ys = m.team == 1 ? -1.0 : 1.0; float64 best = 1e9;
            V3 ff = vnorm(vflat(m.f));
            for (int64 q = 0; q < KO_PADS.size() / 2; q++) {
                V3 pp = v3(KO_PADS[q * 2], KO_PADS[q * 2 + 1] * ys, 0.0);
                V3 dd = vflat(vsub(pp, m.p)); float64 dl = vlen(dd);
                if (dl < 150.0 || dl > 1150.0) continue;
                if (vdot(vnorm(dd), ff) < 0.79) continue;
                if (dl < best) { best = dl; g_ko_pad = pp; g_ko_pad_on = true; }
            }
        }
    }
    int64 k = f - g_ko_t0;
    if (k < 0 || k > 520) { g_ko_phase = 2; g_ko_last = std::format("{} kickoff: timed out", g_ko_kind); return false; }
    c = ctl0();
    c.th = 1.0; c.boost = true;
    if (k < g_ko_jump) {
        if (!centre) { g_ko_phase = 2; g_ko_last = std::format("{} kickoff: ball moved before the flip, brain took over", g_ko_kind); return false; }
        V3 tgt = vsub(v3(0.0, 0.0, 93.0), vmul(m.r, g_ko_aim * g_ko_side));
        if (g_ko_pad_on) {
            V3 dp = vflat(vsub(g_ko_pad, m.p));
            if (vdot(dp, m.f) > 30.0) tgt = g_ko_pad; else g_ko_pad_on = false;
        }
        V3 d = vsub(tgt, m.p);
        c.st = clamp(atan2(vdot(d, m.r), vdot(d, m.f)) * 3.0, -1.0, 1.0);
        st = std::format("kickoff ({}): boosting", g_ko_kind);
        return true;
    }
    if (g_ko_sub == 0) { g_ko_sub = 1; g_ko_sf = f; }
    if (g_ko_sub == 1 && f - g_ko_sf >= g_ko_hold) { g_ko_sub = 2; g_ko_sf = f; }
    if (g_ko_sub == 2) {
        if (!m.ground && f - g_ko_sf >= 2) { g_ko_sub = 3; g_ko_sf = f; }
        else if (f - g_ko_sf > 30) { g_ko_phase = 2; g_ko_last = std::format("#{} {} kickoff: never left the ground, brain took over", g_ko_count, g_ko_kind); return false; }
    }
    if (g_ko_sub == 3) {
        if (m.dj) { g_ko_sub = 4; g_ko_sf = f; }
        else if (f - g_ko_sf > 8 || m.ground) { g_ko_phase = 2; g_ko_last = std::format("#{} {} kickoff: dodge not taken, brain took over", g_ko_count, g_ko_kind); return false; }
    }
    if (g_ko_sub == 5) {
        if (!centre) { g_ko_phase = 2; return false; }
        V3 d = vsub(v3(0.0, 0.0, 93.0), m.p);
        c.st = clamp(atan2(vdot(d, m.r), vdot(d, m.f)) * 8.0, -1.0, 1.0);
        c.th = 1.0; c.boost = true;
        st = "kickoff: through the ball";
        if (S("ko_5050")) {
            float64 dist = vlen(vflat(d));
            float64 closing = vdot(vflat(m.v), vnorm(vflat(d)));
            if (g_ko_f5 == 0 && m.ground && closing > 500.0 && dist < closing * gv("ko_5050_t") + 130.0) { g_ko_f5 = 1; g_ko_f5f = f; }
            if (g_ko_f5 == 1) { c.jump = true; st = "kickoff: jumping for the 50/50"; if (f - g_ko_f5f >= 3) { g_ko_f5 = 2; g_ko_f5f = f; } }
            else if (g_ko_f5 == 2) {
                st = "kickoff: 50/50 jump released";
                if (!m.ground && f - g_ko_f5f >= 2) { g_ko_f5 = 3; g_ko_f5f = f; }
                else if (f - g_ko_f5f > 30) g_ko_f5 = 4;
            }
            if (g_ko_f5 == 3) {
                c.jump = true; c.pi = -1.0; c.df = 1.0; c.ya = 0.0; c.ro = 0.0; c.dr = 0.0; c.st = 0.0;
                st = "kickoff: flipping into the ball";
                if (m.dj || f - g_ko_f5f > 8) g_ko_f5 = 4;
            }
        }
        return true;
    }
    if (g_ko_sub == 1) { c.jump = true; st = "kickoff: jump"; return true; }
    if (g_ko_sub == 2) { st = "kickoff: jump released"; return true; }
    if (g_ko_sub == 3) {
        c.jump = true; c.pi = -1.0; c.ro = g_ko_side; c.df = 1.0; c.dr = g_ko_side;
        st = "kickoff: diagonal flip"; return true;
    }
    c.pi = 1.0; c.df = -1.0; c.ro = g_ko_side;
    if (m.ground && f - g_ko_sf > 6) {
        g_ko_last = std::format("#{} {} speed flip: landed {} after {:.2f} s, {:.0f} uu/s", g_ko_count, g_ko_kind,
            m.u.z > 0.8 ? "on its wheels" : "badly", static_cast<float64>(k) / 120.0, vlen(m.v));
        if (m.u.z < 0.8) { g_ko_phase = 2; return false; }
        g_ko_sub = 5; g_ko_sf = f;
        V3 d = vsub(v3(0.0, 0.0, 93.0), m.p);
        c = ctl0(); c.th = 1.0; c.boost = true;
        c.st = clamp(atan2(vdot(d, m.r), vdot(d, m.f)) * 8.0, -1.0, 1.0);
        st = "kickoff: through the ball"; return true;
    }
    if (f - g_ko_sf > 300) { g_ko_phase = 2; g_ko_last = std::format("{} kickoff: no landing in time", g_ko_kind); return false; }
    st = "kickoff: cancel + roll";
    return true;
}

bool g_ndr_on = false; int64 g_ndr_t = 0; bool g_ndr_prev_used = false;
int64 g_ndr_resets = 0; int64 g_ndr_taken = 0; int64 g_ndr_done = 0; std::string g_ndr_last = "";
int64 g_ndr_next_roll = 0; int64 g_ndr_wall = 0; bool g_ndr_from_wall = false;
bool nn_double_tick(Me& m, int64 now, Ctl& c, std::string& st) {
    V3 pb = v3(0.0, 0.0, 0.0); V3 vb = pb;
    if (!dr_ball(pb, vb)) { g_ndr_on = false; return false; }
    float64 d = vlen(vsub(m.p, pb));
    bool used = m.jumped || m.dj;
    bool reset_now = g_ndr_prev_used && !used && d < 150.0 && vdot(m.u, vnorm(vsub(m.p, pb))) > 0.85 && m.p.z > 160.0;
    g_ndr_prev_used = used;
    if (!g_ndr_on && now >= g_ndr_next_roll && m.ground && m.u.z > 0.9 && m.boost >= gv("nn_double_boost")) {
        float64 sx = pb.x > 0.0 ? 1.0 : -1.0;
        bool att_half = enemy_goal(m.team).y * pb.y > 0.0 && abs(pb.y) < 4200.0;
        float64 bsp = vlen(vflat(vb));
        bool to_wall = pb.z < 220.0 && abs(pb.x) > 1800.0 && vb.x * sx > 450.0 && bsp > 1100.0 && bsp < 1420.0;
        bool behind = (pb.x - m.p.x) * sx > 150.0 && d < 1800.0;
        if (to_wall && att_half && behind) {
            g_ndr_next_roll = now + 4000; g_ndr_wall++;
            if (ce_rand() * 100.0 < gv("nn_double_pct")) {
                g_ndr_on = true; g_ndr_t = now; g_ndr_taken++; g_ndr_from_wall = true;
                g_dr_last = now; g_dr_tries++; g_dr_t0 = now; g_dr_boostf = 0; g_dr_backup = false; g_dr_v1 = 0.0; g_dr_v2 = 0.0; g_dr_resets = 0;
                g_dr_pused = used; g_dr_flip_neutral = false;
                ab_reset();
                dr_go(DR_SETUP, now, "autopilot wall play: going for a double reset");
            } else g_ndr_last = std::format("wall play #{}: dice said the brain plays it", g_ndr_wall);
        }
    }
    if (!g_ndr_on) {
        if (!reset_now) return false;
        g_ndr_resets++;
        if (!S("nn_double_brain")) { g_ndr_last = std::format("reset #{}: brain's flip reset, brain mustys", g_ndr_resets); return false; }
        float64 t_left = dr_time_to(pb.z, vb.z, 300.0);
        if (t_left < max(gv("dr_need_t"), gv("dr_soft_t"))) { g_ndr_last = std::format("reset #{}: ball low in {:.1f} s, brain mustys", g_ndr_resets, t_left); return false; }
        float64 rel = vlen(vsub(vb, m.v));
        if (rel > gv("dr_soft_rel")) { g_ndr_last = std::format("reset #{}: ball leaving at {:.0f} uu/s, too hard for a second, brain mustys", g_ndr_resets, rel); return false; }
        if (ce_rand() * 100.0 >= gv("nn_double_pct")) { g_ndr_last = std::format("reset #{}: dice said musty", g_ndr_resets); return false; }
        g_ndr_on = true; g_ndr_t = now; g_ndr_taken++; g_ndr_from_wall = false;
        g_dr_last = now; g_dr_resets = 1; g_dr_backup = false; g_dr_boostf = 0; g_dr_t0 = now;
        g_dr_r1_s = static_cast<float64>(now) / 1000.0; g_dr_pused = false; g_dr_flip_neutral = false;
        dr_go(DR_R1_OK, now, "brain reset 1, going for a second");
    }
    if ((g_dr_state == DR_SHOT && !g_dr_flick) || g_dr_state == DR_RECOVER || g_dr_state == DR_FAILED || g_dr_state == DR_IDLE || now - g_ndr_t > (g_ndr_from_wall ? 11000 : 6500)) {
        if (g_dr_state == DR_RECOVER && g_dr_flick) { g_ndr_done++; g_ndr_last = std::format("double reset #{} done, flicked", g_ndr_done); }
        else if (g_dr_state == DR_SHOT && !g_dr_backup) { g_ndr_done++; g_ndr_last = std::format("double reset #{} done, brain mustys", g_ndr_done); }
        else if (g_dr_state == DR_SHOT) g_ndr_last = "no time for reset 2 after all, brain mustys";
        else g_ndr_last = "second reset missed (" + g_dr_why + "), brain plays on";
        g_ndr_on = false;
        return false;
    }
    float64 keep_mode = gv("ab_mode"); float64 keep_goal = gv("ab_goal");
    g_set["ab_mode"] = 3.0; g_set["ab_goal"] = 1.0;
    aerial_tick(m, 0, now, c);
    g_set["ab_mode"] = keep_mode; g_set["ab_goal"] = keep_goal;
    st = "autopilot: double reset, " + dr_name(g_dr_state);
    return true;
}

bool g_nbz_on = false; int64 g_nbz_roof_t = 0; int64 g_nbz_next = 0; int64 g_nbz_chances = 0; int64 g_nbz_taken = 0; std::string g_nbz_last = "";
bool nn_breezi_tick(Me& m, int64 now, Ctl& c, std::string& st) {
    V3 pb = v3(0.0, 0.0, 0.0); V3 vb = pb;
    if (!dr_ball(pb, vb)) { g_nbz_on = false; return false; }
    if (!g_nbz_on) {
        if (!bz_on_roof(m, pb, vb)) { g_nbz_roof_t = 0; return false; }
        if (g_nbz_roof_t == 0) g_nbz_roof_t = now;
        if (now - g_nbz_roof_t < static_cast<int64>(gv("nn_bz_settle") * 1000.0) || now < g_nbz_next) return false;
        V3 goal = enemy_goal(m.team);
        V3 gdir = vnorm(vflat(vsub(goal, pb)));
        float64 hd = abs(atan2(vdot(gdir, m.r), vdot(gdir, m.f))) * 57.3;
        float64 gd = vlen(vflat(vsub(goal, pb)));
        float64 threat = bz_threat(m, pb);
        if (hd > gv("bz_aim_max") || gd < 1800.0 || gd > 7000.0) return false;
        if (threat < gv("nn_bz_time")) { g_nbz_last = std::format("dribble: opponent {:.1f} s away, no time", threat); return false; }
        g_nbz_next = now + 3000; g_nbz_chances++;
        if (ce_rand() * 100.0 >= gv("nn_bz_pct")) { g_nbz_last = std::format("dribble #{}: dice said keep dribbling", g_nbz_chances); return false; }
        g_nbz_on = true; g_nbz_taken++;
        g_bz_state = BZ_IDLE; g_bz_last = now;
    }
    bool mine = bz_tick(m, now, c);
    if (!mine) {
        g_nbz_on = false; g_nbz_roof_t = 0;
        g_nbz_last = std::format("breezi #{}: {}", g_nbz_taken, g_bz_result.size() > 0 ? g_bz_result : g_bz_why);
        return false;
    }
    st = "autopilot: breezi, " + bz_name(g_bz_state);
    return true;
}

std::vector<float32> g_rp_w;
bool g_rp_ready = false;
std::vector<float64> g_rp_lut;
std::vector<float32> g_rp_x;
std::vector<float32> g_rp_a;
std::vector<float32> g_rp_b;
std::vector<float32> g_rp_q;
std::vector<float32> g_rp_kv;
std::vector<float32> g_rp_kn;
std::vector<float32> g_rp_kk;
std::vector<float32> g_rp_out;
int64 g_rp_p = 0;

float64 rp_erf(float64 x) {
    float64 a = abs(x);
    float64 t = 1.0 / (1.0 + 0.3275911 * a);
    float64 y = 1.0 - (((((1.061405429 * t - 1.453152027) * t) + 1.421413741) * t - 0.284496736) * t + 0.254829592) * t * exp(-a * a);
    return x < 0.0 ? -y : y;
}
void rp_gelu(std::vector<float32>& v, int64 o, int64 n) {
    for (int64 j = 0; j < n; j++) {
        float64 x = static_cast<float64>(v[o + j]);
        v[o + j] = static_cast<float32>(x * 0.5 * (1.0 + rp_erf(x * 0.7071067811865476)));
    }
}
void rp_mat(std::vector<float32>& x, int64 xo, int64 nin, int64 nout, int64 wo, int64 bo, std::vector<float32>& y, int64 yo) {
    for (int64 j = 0; j < nout; j++) y[yo + j] = g_rp_w[bo + j];
    int64 n8 = (nout / 8) * 8;
    int64 wb = reinterpret_cast<int64>(&g_rp_w[0]);
    int64 yb = reinterpret_cast<int64>(&y[0]) + yo * 4;
    for (int64 i = 0; i < nin; i++) {
        float32 x0 = x[xo + i];
        if (x0 == 0.0f) continue;
        int64 r0 = wb + (wo + i * nout) * 4;
        __m256 v0 = __m256_set1(static_cast<float64>(x0));
        for (int64 j = 0; j < n8; j = j + 8) {
            int64 jb = j * 4;
            __m256 s = __m256_load(yb + jb);
            s = s + v0 * __m256_load(r0 + jb);
            __m256_store(yb + jb, s);
        }
        for (int64 j = n8; j < nout; j++) y[yo + j] = y[yo + j] + x0 * g_rp_w[wo + i * nout + j];
    }
}
void rp_lin(std::vector<float32>& x, int64 xo, int64 nin, int64 nout, std::vector<float32>& y, int64 yo) {
    int64 wo = g_rp_p;
    rp_mat(x, xo, nin, nout, wo, wo + nin * nout, y, yo);
    g_rp_p = wo + nin * nout + nout;
}
void rp_norm(std::vector<float32>& x, int64 xo, int64 wo, std::vector<float32>& y, int64 yo) {
    float64 mean = 0.0;
    for (int64 j = 0; j < 128; j++) mean = mean + static_cast<float64>(x[xo + j]);
    mean = mean / 128.0;
    float64 var = 0.0;
    for (int64 j = 0; j < 128; j++) { float64 d = static_cast<float64>(x[xo + j]) - mean; var = var + d * d; }
    float64 inv = 1.0 / sqrt(var / 128.0 + 1e-5);
    for (int64 j = 0; j < 128; j++)
        y[yo + j] = static_cast<float32>((static_cast<float64>(x[xo + j]) - mean) * inv * static_cast<float64>(g_rp_w[wo + j]) + static_cast<float64>(g_rp_w[wo + 128 + j]));
}
void rp_mlp(std::vector<float32>& x, int64 xo, int64 nin, int64 hid, int64 nout, std::vector<float32>& out, int64 oo) {
    rp_lin(x, xo, nin, hid, g_rp_a, 0); rp_gelu(g_rp_a, 0, hid);
    rp_lin(g_rp_a, 0, hid, hid, g_rp_b, 0); rp_gelu(g_rp_b, 0, hid);
    rp_lin(g_rp_b, 0, hid, hid, g_rp_a, 0); rp_gelu(g_rp_a, 0, hid);
    rp_lin(g_rp_a, 0, hid, nout, out, oo);
}

void rp_forward() {
    g_rp_p = 0;
    rp_mlp(g_rp_x, 0, 30, 128, 128, g_rp_q, 0);
    int64 wp = g_rp_p;
    std::vector<bool> used;
    for (int64 s = 0; s < 5; s++) {
        g_rp_p = wp;
        rp_mlp(g_rp_x, 32 + s * 21, 21, 128, 128, g_rp_kv, s * 128);
        used.push_back(g_rp_x[32 + s * 21 + 15] != 0.0f);
    }
    for (int64 k = 0; k < 3; k++) used.push_back(true);
    rp_mlp(g_rp_x, 137, 54, 128, 128, g_rp_kv, 5 * 128);
    rp_mlp(g_rp_x, 191, 48, 128, 128, g_rp_kv, 6 * 128);
    int64 bp = g_rp_p;
    for (int64 j = 0; j < 128; j++) g_rp_kv[7 * 128 + j] = -1e30f;
    for (int64 i = 0; i < 34; i++) {
        g_rp_p = bp;
        rp_lin(g_rp_x, 239 + i * 5, 5, 32, g_rp_a, 0); rp_gelu(g_rp_a, 0, 32);
        rp_lin(g_rp_a, 0, 32, 32, g_rp_b, 0); rp_gelu(g_rp_b, 0, 32);
        rp_lin(g_rp_b, 0, 32, 32, g_rp_a, 0); rp_gelu(g_rp_a, 0, 32);
        rp_lin(g_rp_a, 0, 32, 128, g_rp_b, 0);
        for (int64 j = 0; j < 128; j++) if (g_rp_b[j] > g_rp_kv[7 * 128 + j]) g_rp_kv[7 * 128 + j] = g_rp_b[j];
    }
    for (int64 L = 0; L < 4; L++) {
        int64 nq = g_rp_p; int64 nk = nq + 256; int64 wq = nk + 256;
        int64 wkv = wq + 128 * 128; int64 bq = wkv + 128 * 256; int64 bkv = bq + 128;
        int64 wo = bkv + 256; int64 bo = wo + 128 * 128; int64 nm = bo + 128;
        rp_norm(g_rp_q, 0, nq, g_rp_a, 0);
        rp_mat(g_rp_a, 0, 128, 128, wq, bq, g_rp_b, 0);
        for (int64 t = 0; t < 8; t++) {
            rp_norm(g_rp_kv, t * 128, nk, g_rp_kn, t * 128);
            rp_mat(g_rp_kn, t * 128, 128, 256, wkv, bkv, g_rp_kk, t * 256);
        }
        for (int64 h = 0; h < 4; h++) {
            std::vector<float64> sc; sc.resize(8);
            float64 mx = -1e30;
            for (int64 t = 0; t < 8; t++) {
                float64 d = -1e30;
                if (used[t]) {
                    d = 0.0;
                    for (int64 j = 0; j < 32; j++) d = d + static_cast<float64>(g_rp_b[h * 32 + j]) * static_cast<float64>(g_rp_kk[t * 256 + h * 32 + j]);
                    d = d / 5.656854249492381;
                }
                sc[t] = d;
                if (d > mx) mx = d;
            }
            float64 z = 0.0;
            for (int64 t = 0; t < 8; t++) { sc[t] = used[t] ? exp(sc[t] - mx) : 0.0; z = z + sc[t]; }
            for (int64 j = 0; j < 32; j++) {
                float64 v = 0.0;
                for (int64 t = 0; t < 8; t++) v = v + sc[t] * static_cast<float64>(g_rp_kk[t * 256 + 128 + h * 32 + j]);
                g_rp_a[h * 32 + j] = static_cast<float32>(v / z);
            }
        }
        rp_mat(g_rp_a, 0, 128, 128, wo, bo, g_rp_b, 0);
        for (int64 j = 0; j < 128; j++) g_rp_q[j] = g_rp_q[j] + g_rp_b[j];
        rp_norm(g_rp_q, 0, nm, g_rp_a, 0);
        g_rp_p = nm + 256;
        rp_lin(g_rp_a, 0, 128, 512, g_rp_b, 0); rp_gelu(g_rp_b, 0, 512);
        rp_lin(g_rp_b, 0, 512, 128, g_rp_a, 0);
        for (int64 j = 0; j < 128; j++) g_rp_q[j] = g_rp_q[j] + g_rp_a[j];
    }
    int64 sn = g_rp_p;
    rp_norm(g_rp_q, 0, sn, g_rp_a, 0);
    int64 we = sn + 256;
    for (int64 j = 0; j < 276; j++) g_rp_out[j] = 0.0f;
    for (int64 i = 0; i < 128; i++) {
        float32 x0 = g_rp_a[i];
        for (int64 j = 0; j < 276; j++) g_rp_out[j] = g_rp_out[j] + x0 * g_rp_w[we + i * 276 + j];
    }
    if (g_rp_x[30] > 0.5f) {
        int64 pm = we + 128 * 276;
        std::vector<float32> t;
        for (int64 j = 0; j < 276; j++) t.push_back(g_rp_out[j]);
        for (int64 j = 0; j < 276; j++) g_rp_out[j] = t[static_cast<int64>(g_rp_w[pm + j] + 0.5f)];
    }
}

void rp_add(float64 th, float64 st, float64 pi, float64 ya, float64 ro, float64 ju, float64 bo, float64 hb) {
    std::vector<float64> r = {th, st, pi, ya, ro, ju, bo, hb};
    for (int64 k = 0; k < 8; k++) g_rp_lut.push_back(round(r[k] * 1000.0) / 1000.0);
}
void rp_build_lut() {
    g_rp_lut.clear();
    std::vector<float64> thr = {-1.0, 0.0, 0.5, 1.0};
    std::vector<float64> five = {-1.0, -0.5, 0.0, 0.5, 1.0};
    for (int64 a = 0; a < 4; a++) for (int64 s = 0; s < 5; s++) for (int64 bo = 0; bo < 2; bo++) for (int64 hb = 0; hb < 2; hb++) {
        if (bo == 1 && thr[a] != 1.0) continue;
        rp_add(thr[a], five[s], 0.0, five[s], 0.0, 0.0, static_cast<float64>(bo), static_cast<float64>(hb));
    }
    for (int64 p = 0; p < 5; p++) for (int64 y = 0; y < 5; y++) for (int64 r = 0; r < 5; r++) {
        float64 pi = five[p]; float64 ya = five[y]; float64 ro = five[r];
        if (pi == 0.0 && ro == 0.0) continue;
        if (max(abs(pi), max(abs(ya), abs(ro))) < 1.0) continue;
        for (int64 bo = 0; bo < 2; bo++) rp_add(static_cast<float64>(bo), ya, pi, ya, ro, 0.0, static_cast<float64>(bo), 0.0);
    }
    for (int64 k = 0; k < 17; k++) {
        float64 pi = 0.0; float64 ro = 0.0;
        if (k > 0) {
            float64 ang = static_cast<float64>(k - 1) * 0.39269908169872414;
            pi = sin(ang); ro = cos(ang);
            float64 m = max(abs(pi), abs(ro));
            pi = pi / m; ro = ro / m;
        }
        for (int64 bo = 0; bo < 2; bo++) rp_add(static_cast<float64>(bo), 0.0, pi, 0.0, ro, 1.0, static_cast<float64>(bo), 1.0);
    }
}

bool rp_load() {
    std::string meta = file_read("brains/od_c/meta.txt");
    if (meta.size() == 0 || meta_val(meta, "kind") != "od_c") return false;
    int64 chunks = std::stoll(meta_val(meta, "chunks"));
    int64 floats = std::stoll(meta_val(meta, "floats"));
    std::vector<float32> w;
    w.resize(floats);
    uint64 dst = reinterpret_cast<uint64>(&w[0]);
    int64 total = 0;
    for (int64 i = 0; i < chunks; i++) {
        std::vector<uint8> b = file_read_bytes(std::format("brains/od_c/w{:02d}.bin", i));
        if (b.size() == 0 || total + b.size() > floats * 4) return false;
        memcpy(reinterpret_cast<void*>(dst + static_cast<uint64>(total)), reinterpret_cast<void*>(reinterpret_cast<uint64>(&b[0])), b.size());
        total += b.size();
    }
    if (total != floats * 4) return false;
    g_rp_w = w;
    g_rp_x.resize(409); g_rp_a.resize(512); g_rp_b.resize(512); g_rp_q.resize(128);
    g_rp_kv.resize(1024); g_rp_kn.resize(1024); g_rp_kk.resize(2048); g_rp_out.resize(276);
    rp_build_lut();
    if (g_rp_lut.size() != 276 * 8) return false;
    for (int64 i = 0; i < 409; i++) g_rp_x[i] = static_cast<float32>(static_cast<float64>((i * 37) % 101) / 50.0 - 1.0);
    rp_forward();
    int64 best = 0;
    for (int64 j = 1; j < 276; j++) if (g_rp_out[j] > g_rp_out[best]) best = j;
    int64 want = std::stoll(meta_val(meta, "probe_best"));
    float64 wl = std::stod(meta_val(meta, "probe_logit"));
    float64 w0 = std::stod(meta_val(meta, "probe_l0"));
    if (best != want || abs(static_cast<float64>(g_rp_out[best]) - wl) > 0.1 || abs(static_cast<float64>(g_rp_out[0]) - w0) > 0.1) {
        println(std::format("third model mismatch: got {} {:.3f} {:.3f}", best, g_rp_out[best], g_rp_out[0]));
        return false;
    }
    g_rp_ready = true;
    return true;
}

int64 g_rp_mode = 0;
int64 g_rp_t0 = 0;
int64 g_rp_moved_t = 0;
int64 g_rp_land_t = 0;
bool g_rp_aired = false;
int64 g_rp_dec = -1;
std::vector<float64> g_rp_queue;
bool g_rp_unknown = true;
std::vector<float64> g_rp_cur;
std::vector<float64> g_rp_prev;
float64 g_rp_boost_t = 0.0; float64 g_rp_jump_t = 0.0; float64 g_rp_air_t = 0.0; float64 g_rp_flip_t = 0.0; float64 g_rp_hb = 0.0;
bool g_rp_jumping = false; bool g_rp_jumped = false; bool g_rp_dj = false; bool g_rp_flipped = false; bool g_rp_wasg = true;
float64 g_rp_fdx = 0.0; float64 g_rp_fdy = 0.0;
int64 g_rp_kickoffs = 0; int64 g_rp_dashes = 0;

void rp_reset(bool unknown) {
    g_rp_queue.clear();
    for (int64 k = 0; k < 48; k++) g_rp_queue.push_back(0.0);
    g_rp_cur = {0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0};
    g_rp_prev = g_rp_cur;
    g_rp_unknown = unknown;
    g_rp_boost_t = 0.0; g_rp_jump_t = 0.0; g_rp_air_t = 0.0; g_rp_flip_t = 0.0; g_rp_hb = 0.0;
    g_rp_jumping = false; g_rp_jumped = false; g_rp_dj = false; g_rp_flipped = false; g_rp_wasg = true;
    g_rp_fdx = 0.0; g_rp_fdy = 0.0;
    g_rp_dec = -1;
}

void rp_timers(bool ground) {
    float64 la5 = g_rp_queue[40 + 5]; float64 la6 = g_rp_queue[40 + 6]; float64 la7 = g_rp_queue[40 + 7];
    if (la6 < 0.5 && g_rp_boost_t == 12.0) g_rp_boost_t = 0.0;
    else if (g_rp_boost_t != 0.0 || la6 > 0.5) g_rp_boost_t = min(12.0, g_rp_boost_t + 4.0);
    if (g_rp_wasg && !g_rp_jumping) g_rp_jumped = false;
    if (g_rp_jumping) g_rp_jumping = g_rp_jump_t < 3.0 || (la5 > 0.5 && g_rp_jump_t < 24.0);
    else if (la5 > 0.5 && g_rp_prev[5] < 0.5 && g_rp_wasg) { g_rp_jumping = true; g_rp_jump_t = 0.0; }
    if (g_rp_jumping) { g_rp_jumped = true; g_rp_jump_t = min(24.0, g_rp_jump_t + 4.0); }
    else g_rp_jump_t = 0.0;
    if (ground) { g_rp_dj = false; g_rp_flipped = false; g_rp_air_t = 0.0; g_rp_flip_t = 0.0; g_rp_fdx = 0.0; g_rp_fdy = 0.0; }
    else {
        if (g_rp_jumped && !g_rp_jumping) g_rp_air_t = min(150.0, g_rp_air_t + 4.0);
        else g_rp_air_t = 0.0;
        if (g_rp_jumped && la5 > 0.5 && g_rp_prev[5] < 0.5 && g_rp_air_t < 150.0 && !g_rp_dj && !g_rp_flipped) {
            float64 lp = g_rp_queue[40 + 2]; float64 ly = g_rp_queue[40 + 3]; float64 lr = g_rp_queue[40 + 4];
            if (abs(lp) + abs(ly) + abs(lr) >= 0.5) {
                g_rp_flip_t = 0.0; g_rp_flipped = true;
                g_rp_fdx = -lp; g_rp_fdy = ly + lr;
                float64 n = sqrt(g_rp_fdx * g_rp_fdx + g_rp_fdy * g_rp_fdy);
                if (n > 0.0) { g_rp_fdx = g_rp_fdx / n; g_rp_fdy = g_rp_fdy / n; }
            } else g_rp_dj = true;
        }
    }
    if (g_rp_flipped) g_rp_flip_t = min(120.0, g_rp_flip_t + 4.0);
    g_rp_hb = la7 > 0.5 ? min(1.0, g_rp_hb + 5.0 * 4.0 / 120.0) : max(0.0, g_rp_hb - 2.0 * 4.0 / 120.0);
    g_rp_wasg = ground;
}

void rp_local(V3 v, NnCar& me, int64 o) {
    g_rp_x[o] = static_cast<float32>(vdot(v, me.f));
    g_rp_x[o + 1] = static_cast<float32>(vdot(v, me.r));
    g_rp_x[o + 2] = static_cast<float32>(vdot(v, me.u));
}
void rp_put3(int64 o, V3 v) { g_rp_x[o] = static_cast<float32>(v.x); g_rp_x[o + 1] = static_cast<float32>(v.y); g_rp_x[o + 2] = static_cast<float32>(v.z); }
void rp_neg(int64 o) { g_rp_x[o] = -g_rp_x[o]; }

bool rp_build_obs(Me& m, int64 now) {
    NnCar me;
    if (!nn_read_car(g_nn_car, true, me)) return false;
    uint64 ba = g_g.ru64(g_ge + GE_BALLS);
    uint64 b = g_g.ru64(ba);
    if (!valid_ptr(b)) return false;
    RBS br = g_g.__rvm<RBS>(b + RB_STATE);
    if (!is_finite(br.px)) return false;
    for (int64 i = 0; i < 409; i++) g_rp_x[i] = 0.0f;
    int64 team = m.team < 0 ? 0 : m.team;
    bool orange = team == 1;
    bool kick = abs(static_cast<float64>(br.px)) < 1.0 && abs(static_cast<float64>(br.py)) < 1.0;
    rp_put3(0, me.p); rp_put3(3, me.v); rp_put3(6, me.w); rp_put3(9, me.f); rp_put3(12, me.u);
    g_rp_x[15] = -1.0f;
    g_rp_x[17] = me.ground ? 1.0f : 0.0f;
    g_rp_x[18] = (me.ground || !me.jumped) ? 1.0f : 0.0f;
    g_rp_x[19] = (!g_nf.has_flipped && !g_nf.has_dj && g_nf.air_t < 1.25) ? 1.0f : 0.0f;
    g_rp_x[20] = static_cast<float32>(me.boost / 100.0);
    g_rp_x[21] = static_cast<float32>(g_rp_boost_t); g_rp_x[22] = static_cast<float32>(g_rp_jump_t);
    g_rp_x[23] = static_cast<float32>(g_rp_air_t); g_rp_x[24] = static_cast<float32>(g_rp_flip_t);
    g_rp_x[25] = static_cast<float32>(g_rp_hb); g_rp_x[26] = static_cast<float32>(g_rp_fdx); g_rp_x[27] = static_cast<float32>(g_rp_fdy);
    g_rp_x[28] = g_rp_unknown ? 1.0f : 0.0f;
    g_rp_x[29] = kick ? 1.0f : 0.0f;
    uint64 ca = g_g.ru64(g_ge + GE_CARS);
    int32 cn = g_g.r32(g_ge + GE_CARS + 8);
    int64 s = 0;
    for (int64 i = 0; i < cn && i < 16 && s < 5; i++) {
        uint64 c = g_g.ru64(ca + static_cast<uint64>(i) * 8);
        if (!valid_ptr(c) || c == g_nn_car) continue;
        NnCar t;
        if (!nn_read_car(c, false, t)) continue;
        int64 o = 32 + s * 21;
        rp_local(vsub(t.p, me.p), me, o); rp_local(vsub(t.v, me.v), me, o + 3); rp_local(t.w, me, o + 6);
        rp_local(t.f, me, o + 9); rp_local(t.u, me, o + 12);
        float64 side = car_team(c) == 1 ? 1.0 : -1.0;
        g_rp_x[o + 15] = static_cast<float32>(orange ? -side : side);
        g_rp_x[o + 17] = t.ground ? 1.0f : 0.0f;
        g_rp_x[o + 18] = (t.ground || !t.jumped) ? 1.0f : 0.0f;
        g_rp_x[o + 19] = t.dj ? 0.0f : 1.0f;
        g_rp_x[o + 20] = static_cast<float32>(t.boost / 100.0);
        s++;
    }
    V3 bp = v3(br.px, br.py, br.pz); V3 bv = v3(br.vx, br.vy, br.vz); V3 bw = v3(br.wx, br.wy, br.wz);
    bool pred = bot_predict(now);
    for (int64 k = 0; k < 6; k++) {
        V3 p = bp; V3 v = bv;
        if (k > 0 && pred) {
            int64 idx = static_cast<int64>(static_cast<float64>(k) / SIM_DT) - 1;
            p = bp_at(idx);
            v = vmul(vsub(bp_at(idx), bp_at(idx - 2)), 1.0 / (2.0 * SIM_DT));
        }
        int64 o = 137 + k * 9;
        rp_local(vsub(p, me.p), me, o); rp_local(vsub(v, me.v), me, o + 3); rp_local(bw, me, o + 6);
    }
    if (!g_rp_unknown) for (int64 k = 0; k < 48; k++) g_rp_x[191 + k] = static_cast<float32>(g_rp_queue[k]);
    std::vector<float64> pt;
    nn_pad_timers(pt);
    for (int64 k = 0; k < 34; k++) {
        bool big = k == 3 || k == 4 || k == 15 || k == 18 || k == 29 || k == 30;
        V3 pp = v3(NN_PADS[k * 2], NN_PADS[k * 2 + 1], big ? 73.0 : 70.0);
        int64 o = 239 + k * 5;
        rp_local(vsub(pp, me.p), me, o);
        g_rp_x[o + 3] = big ? 1.0f : 0.12f;
        g_rp_x[o + 4] = static_cast<float32>(pt[k] / 10.0);
    }
    if (orange) for (int64 v = 0; v < 5; v++) { rp_neg(v * 3); rp_neg(v * 3 + 1); }
    if (g_rp_x[0] < 0.0f) {
        for (int64 k = 0; k < 6; k++) {
            int64 o = 137 + k * 9;
            rp_neg(o + 1); rp_neg(o + 4); rp_neg(o + 6); rp_neg(o + 8);
        }
        rp_neg(0); rp_neg(3); rp_neg(7); rp_neg(8); rp_neg(9); rp_neg(12);
        for (int64 n = 0; n < 5; n++) {
            int64 o = 32 + n * 21;
            rp_neg(o + 1); rp_neg(o + 4); rp_neg(o + 6); rp_neg(o + 8); rp_neg(o + 10); rp_neg(o + 13);
        }
        for (int64 k = 0; k < 34; k++) rp_neg(239 + k * 5 + 1);
        for (int64 k = 0; k < 6; k++) { int64 o = 191 + k * 8; rp_neg(o + 1); rp_neg(o + 3); rp_neg(o + 4); }
        rp_neg(29);
        g_rp_x[30] = 1.0f;
    }
    for (int64 k = 0; k < 6; k++) {
        int64 o = 137 + k * 9;
        for (int64 j = 0; j < 9; j++) g_rp_x[o + j] = g_rp_x[o + j] / (j < 6 ? 2300.0f : 6.0f);
    }
    std::vector<float64> nrm = {2300.0, 2300.0, 2300.0, 2300.0, 2300.0, 2300.0, 6.0, 6.0, 6.0};
    for (int64 j = 0; j < 9; j++) g_rp_x[j] = g_rp_x[j] / static_cast<float32>(nrm[j]);
    g_rp_x[16] = g_rp_x[16] / 3.0f; g_rp_x[21] = g_rp_x[21] / 12.0f; g_rp_x[22] = g_rp_x[22] / 24.0f;
    g_rp_x[23] = g_rp_x[23] / 150.0f; g_rp_x[24] = g_rp_x[24] / 120.0f;
    for (int64 n = 0; n < 5; n++) {
        int64 o = 32 + n * 21;
        for (int64 j = 0; j < 9; j++) g_rp_x[o + j] = g_rp_x[o + j] / static_cast<float32>(nrm[j]);
    }
    for (int64 k = 0; k < 34; k++) { int64 o = 239 + k * 5; for (int64 j = 0; j < 3; j++) g_rp_x[o + j] = g_rp_x[o + j] / 2300.0f; }
    return true;
}

int64 rp_step(Me& m, int64 now, bool sample) {
    rp_timers(m.ground);
    if (!rp_build_obs(m, now)) return -1;
    rp_forward();
    int64 best = 0;
    for (int64 j = 1; j < 276; j++) if (g_rp_out[j] > g_rp_out[best]) best = j;
    if (sample) {
        float64 mx = static_cast<float64>(g_rp_out[best]);
        float64 z = 0.0;
        for (int64 j = 0; j < 276; j++) z = z + exp(static_cast<float64>(g_rp_out[j]) - mx);
        float64 r = ce_rand() * z; float64 acc = 0.0;
        for (int64 j = 0; j < 276; j++) { acc = acc + exp(static_cast<float64>(g_rp_out[j]) - mx); if (acc >= r) { best = j; break; } }
    }
    int64 a = best * 8;
    if (g_rp_unknown) { for (int64 q = 0; q < 6; q++) for (int64 k = 0; k < 8; k++) g_rp_queue[q * 8 + k] = g_rp_lut[a + k]; g_rp_unknown = false; }
    g_rp_prev = g_rp_cur;
    for (int64 k = 0; k < 8; k++) g_rp_cur[k] = g_rp_queue[40 + k];
    for (int64 q = 5; q > 0; q--) for (int64 k = 0; k < 8; k++) g_rp_queue[q * 8 + k] = g_rp_queue[(q - 1) * 8 + k];
    for (int64 k = 0; k < 8; k++) g_rp_queue[k] = g_rp_lut[a + k];
    return best;
}

bool rp_tick(Me& m, int64 now, Ctl& c, std::string& st) {
    if (!g_rp_ready || !valid_ptr(g_ge)) { g_rp_mode = 0; return false; }
    uint64 ba = g_g.ru64(g_ge + GE_BALLS);
    if (!valid_ptr(ba) || g_g.r32(g_ge + GE_BALLS + 8) <= 0) { g_rp_mode = 0; return false; }
    uint64 b = g_g.ru64(ba);
    if (!valid_ptr(b)) { g_rp_mode = 0; return false; }
    RBS br = g_g.__rvm<RBS>(b + RB_STATE);
    V3 bp = v3(br.px, br.py, br.pz);
    bool kick = abs(bp.x) < 50.0 && abs(bp.y) < 50.0 && vlen(v3(br.vx, br.vy, br.vz)) < 10.0;
    float64 bd = vlen(vsub(bp, m.p));
    bool wall = m.ground && abs(m.u.z) < 0.35 && m.p.z > 150.0;

    if (kick) {
        if (g_rp_mode != 1) { rp_reset(false); g_rp_mode = 1; g_rp_kickoffs++; }
        g_rp_moved_t = 0;
    } else if (g_rp_mode == 1) {
        if (g_rp_moved_t == 0) g_rp_moved_t = now;
        if (now - g_rp_moved_t > 250) g_rp_mode = 0;
    } else if (g_rp_mode == 0) {
        if (S("nn_mix") && wall && vlen(m.v) > 500.0 && bd > 1200.0) { rp_reset(true); g_rp_mode = 2; }
    } else if (g_rp_mode == 2) {
        if (!wall || bd < 900.0) g_rp_mode = 0;
    } else {
        if (!m.ground) g_rp_aired = true;
        if (g_rp_aired && m.ground && g_rp_land_t == 0) g_rp_land_t = now;
        if ((g_rp_land_t != 0 && now - g_rp_land_t > 100) || bd < 500.0 || now - g_rp_t0 > 1600 || (!g_rp_aired && now - g_rp_t0 > 600)) g_rp_mode = 0;
    }
    if (g_rp_mode == 0) return false;

    int64 tk = nn_clock(now);
    if (g_rp_dec < 0 || tk - g_rp_dec >= 4 || tk < g_rp_dec) {
        g_rp_dec = tk;
        int64 a = rp_step(m, now, g_rp_mode == 1);
        if (a < 0) { g_rp_mode = 0; return false; }
        if (g_rp_mode == 2 && g_rp_lut[a * 8 + 5] > 0.5) { g_rp_mode = 3; g_rp_t0 = now; g_rp_aired = false; g_rp_land_t = 0; g_rp_dashes++; }
    }
    if (g_rp_mode == 2) return false;
    c = ctl0();
    c.th = g_rp_cur[0]; c.st = g_rp_cur[1]; c.pi = g_rp_cur[2]; c.ya = g_rp_cur[3]; c.ro = g_rp_cur[4];
    c.jump = g_rp_cur[5] > 0.5; c.boost = g_rp_cur[6] > 0.5; c.hb = g_rp_cur[7] > 0.5;
    c.df = -c.pi; c.dr = clamp(c.ya + c.ro, -1.0, 1.0);
    st = g_rp_mode == 1 ? "autopilot: kickoff" : "autopilot: wall dash";
    return true;
}

mutex g_tm_m;
std::vector<std::string> g_tm_buf;
int64 g_tm_last_f = -1;
int64 g_tm_sent = 0;
std::string g_tm_status = "";

std::string tm_clean(std::string s) {
    std::string o = "";
    for (int64 i = 0; i < s.size(); i++) {
        int64 ch = static_cast<int64>(s[i]) & 0xFF;
        if (ch == 34 || ch == 92) o = o + "'";
        else if (ch < 32) o = o + " ";
        else o = o + s.substr(i, 1);
    }
    return o;
}

void tm_record(Me& m, int64 kind, std::string st, Ctl& c) {
    if (!tm_live()) return;
    int64 f = phys_frame();
    if (f == g_tm_last_f) return;
    g_tm_last_f = f;
    uint32 bits = 0;
    if (c.hb) bits = bits | 1u;
    if (c.jump) bits = bits | 2u;
    if (c.boost) bits = bits | 4u;
    std::string a = std::format("{{\"f\":{},\"k\":{},\"a\":{},\"dr\":{},\"bz\":{}", f, kind, g_nn_action, g_dr_state, g_bz_state);
    std::string b = std::format(",\"c\":[{:.2f},{:.2f},{:.2f},{:.2f},{:.2f},{:.2f},{:.2f},{}]", c.th, c.st, c.pi, c.ya, c.ro, c.df, c.dr, bits);
    std::string nn = kind == 40 ? std::format(",\"conf\":{:.3f},\"ent\":{:.2f},\"top\":\"{}\"", g_nn_conf, g_nn_ent, g_nn_top) : "";
    std::string item = a + b + nn + ",\"s\":\"" + tm_clean(st.substr(0, 90)) + "\"}";
    g_tm_m.lock();
    if (g_tm_buf.size() < 4000) g_tm_buf.push_back(item);
    g_tm_m.unlock();
}

void tm_routine(int64 data) {
    if (!tm_live()) { g_tm_m.lock(); g_tm_buf.clear(); g_tm_m.unlock(); g_tm_status = ""; sleep_ms(200); return; }
    sleep_ms(100);
    g_tm_m.lock();
    std::vector<std::string> items = g_tm_buf;
    g_tm_buf.clear();
    g_tm_m.unlock();
    if (items.size() == 0) return;
    std::string body = "{\"kind\":\"decisions\",\"items\":[";
    for (int64 i = 0; i < items.size(); i++) body = body + (i > 0 ? "," : "") + items[i];
    body = body + "]}";
    http_response_t r = http_post(std::format("http://127.0.0.1:{}/odpi", static_cast<int64>(gv("tm_port"))), "application/json", body, 1500);
    if (r.status == 200) { g_tm_sent = g_tm_sent + items.size(); g_tm_status = std::format("streaming: {} frames sent", g_tm_sent); }
    else g_tm_status = "OD_Plus-Intelligence not running on this PC (start its MCP server)";
}

mutex g_bf_m;
int64 g_bf_overlap = 0;
const std::string BS_ADDR = "127.0.0.1";
const int64       BS_PORT = 47557;

udp_t g_bs_sock;
bool  g_bs_sock_ok = false;
int64 g_bs_seq      = 0;
int64 g_bs_last_rx  = 0;
int64 g_bs_last_tx  = 0;

uint64 g_bs_pc2  = 0;
uint64 g_bs_car2 = 0;
bool   g_bs_ov_on = false;

void bs_init_sock() {
    if (g_bs_sock_ok) return;
    g_bs_sock = udp_create();
    g_bs_sock_ok = g_bs_sock.is_open();
}

void bs_ping() {
    bs_init_sock();
    if (!g_bs_sock_ok) return;
    int64 now = get_tickcount64();
    g_bs_last_tx = now;
    g_bs_seq = g_bs_seq + 1;
    std::vector<uint8> pkt(20);
    pkt[0] = 66u; pkt[1] = 83u; pkt[2] = 89u; pkt[3] = 78u;
    pkt[4] = 1u; pkt[5] = 1u; pkt[6] = 0u; pkt[7] = 0u;
    uint32 seq = static_cast<uint32>(g_bs_seq);
    pkt[8]  = static_cast<uint8>(seq & 0xFFu);
    pkt[9]  = static_cast<uint8>((seq >> 8) & 0xFFu);
    pkt[10] = static_cast<uint8>((seq >> 16) & 0xFFu);
    pkt[11] = static_cast<uint8>((seq >> 24) & 0xFFu);
    send_to(g_bs_sock, pkt, BS_ADDR, BS_PORT);
    std::vector<uint8> r = g_bs_sock.recv(200);
    if (r.size() >= 20 && r[0] == 66u && r[1] == 83u && r[2] == 89u && r[3] == 78u) g_bs_last_rx = get_tickcount64();
}

void bs_routine(int64 data) {
    if (S("bs_on")) bs_ping();
    sleep_ms(500);
}

bool bs_helper_up()  { return g_bs_last_rx != 0 && get_tickcount64() - g_bs_last_rx < 3000; }
bool bs_p2_present() { return g_bs_car2 != 0; }

void bs_resolve_p2() {
    g_bs_pc2 = 0; g_bs_car2 = 0;
    uint64 eng = g_g.ru64(g_base + RVA_GENGINE);
    if (!valid_ptr(eng)) return;
    uint64 arr = g_g.ru64(eng + ENG_GAMEPLAYERS);
    int64  n   = g_g.r32(eng + ENG_GAMEPLAYERS + 8);
    if (!valid_ptr(arr) || n < 2) return;
    uint64 lp = g_g.ru64(arr + 8);
    uint64 pc = valid_ptr(lp) ? g_g.ru64(lp + LP_ACTOR) : 0;
    if (!valid_ptr(pc)) return;
    uint64 c2 = g_g.ru64(pc + O_CLASS);
    if (!safe_w(pc) || !valid_ptr(c2) || name_of(g_g.ru64(g_base + RVA_GNAMES), g_g.r32(c2 + O_NAME)).find("PlayerController") < 0) return;
    uint64 cls = g_g.ru64(pc + O_CLASS);
    if (!valid_ptr(cls) || g_g.r32(cls + 0x90) < PCTA_SIZE) return;
    uint64 car = g_g.ru64(pc + PCTA_CAR);
    if (!valid_ptr(car)) return;
    g_bs_pc2 = pc; g_bs_car2 = car;
}

bool bs_read_me_car(uint64 car, Me& m) {
    if (!valid_ptr(car)) return false;
    RBS s = g_g.__rvm<RBS>(car + RB_STATE);
    if (!is_finite(s.px) || abs(s.px) > 20000.0) return false;
    float64 x = s.qx; float64 y = s.qy; float64 z = s.qz; float64 w = s.qw;
    m.f = v3(1.0 - 2.0 * (y * y + z * z), 2.0 * (x * y + w * z), 2.0 * (x * z - w * y));
    m.r = v3(2.0 * (x * y - w * z), 1.0 - 2.0 * (x * x + z * z), 2.0 * (y * z + w * x));
    m.u = v3(2.0 * (x * z + w * y), 2.0 * (y * z - w * x), 1.0 - 2.0 * (x * x + y * y));
    m.p = v3(s.px, s.py, s.pz); m.v = v3(s.vx, s.vy, s.vz); m.w = v3(s.wx, s.wy, s.wz);
    uint32 fl = g_g.ru32(car + V_FLAGS);
    m.ground = (fl & 0x10u) != 0;
    m.jumped = (fl & 0x4u) != 0;
    m.dj     = (fl & 0x8u) != 0;
    uint64 bc = g_g.ru64(car + V_BOOST);
    m.boost = valid_ptr(bc) ? static_cast<float64>(g_g.rf32(bc + BOOST_CUR)) * 100.0 : 0.0;
    if (valid_ptr(bc) && g_g.r32(bc + BOOST_UNLIMITED) > 0) m.boost = 100.0;
    m.team = car_team(car);
    return true;
}

void bs_override_write(uint64 pc, Ctl c, bool want_jump, bool want_boost, bool want_hb) {
    if (!valid_ptr(pc)) return;
    uint64 o = pc + PCTA_OVERRIDE;
    wsf32(o + 0,  static_cast<float32>(clamp(c.th, -1.0, 1.0)));
    wsf32(o + 4,  static_cast<float32>(clamp(c.st, -1.0, 1.0)));
    wsf32(o + 8,  static_cast<float32>(clamp(c.pi, -1.0, 1.0)));
    wsf32(o + 12, static_cast<float32>(clamp(c.ya, -1.0, 1.0)));
    wsf32(o + 16, static_cast<float32>(clamp(c.ro, -1.0, 1.0)));
    wsf32(o + 20, static_cast<float32>(clamp(c.df, -1.0, 1.0)));
    wsf32(o + 24, static_cast<float32>(clamp(c.dr, -1.0, 1.0)));
    uint32 bits = 0u;
    if (want_hb)    bits = bits | 0x1u;
    if (want_jump)  bits = bits | 0x2u;
    if (want_boost) bits = bits | 0xCu;
    wsu32(o + 0x1C, bits);
    uint32 f = g_g.ru32(pc + PCTA_FLAGS);
    if ((f & 0x4u) == 0) wsu32(pc + PCTA_FLAGS, f | 0x4u);
}

void bs_override_release(uint64 pc) {
    if (!valid_ptr(pc)) return;
    uint64 o = pc + PCTA_OVERRIDE;
    int64 i = 0;
    while (i < 7) { wsf32(o + static_cast<uint64>(i) * 4, 0.0f); i = i + 1; }
    wsu32(o + 0x1C, 0);
    wsu32(pc + PCTA_FLAGS, g_g.ru32(pc + PCTA_FLAGS) & ~0x4u);
}

std::vector<float64> g_bs_nn_prev     = {0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0};
std::vector<float64> g_bs_gal_applied = {0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0};
bool    g_bs_gal_self_fj     = true;
float64 g_bs_gal_self_boost  = 0.0;
bool    g_bs_gal_self_ground = true;
bool    g_bs_nn_near_ball    = false;
int64   g_bs_nn_action       = -1;
int64   g_bs_nn_dec_tick     = -1;
int64   g_bs_gal_pending     = -1;
int64   g_bs_gal_apply_tick  = 0;
int64   g_bs_gal_last_tick   = -1;
int64   g_bs_gal_air_ms      = 0;
NnFlags g_bs_nf;
bool    g_bs_nf_ok = false;
std::unordered_map<uint64, float64> g_bs_gal_air;

void bs_nf_reset() {
    g_bs_nf.has_flipped = false; g_bs_nf.has_dj = false; g_bs_nf.flip_t = 9.0; g_bs_nf.air_t = 0.0;
    g_bs_nf.hb_val = 0.0; g_bs_nf.air_tot = 0.0; g_bs_nf.last_ms = 0; g_bs_nf.was_ground = true;
    g_bs_nf_ok = true;
}

void bs_brain_swap() {
    std::vector<float64> tp = g_nn_prev;     g_nn_prev     = g_bs_nn_prev;     g_bs_nn_prev     = tp;
    std::vector<float64> ta = g_gal_applied; g_gal_applied = g_bs_gal_applied; g_bs_gal_applied = ta;
    bool    tfj = g_gal_self_fj;     g_gal_self_fj     = g_bs_gal_self_fj;     g_bs_gal_self_fj     = tfj;
    float64 tb  = g_gal_self_boost;  g_gal_self_boost  = g_bs_gal_self_boost;  g_bs_gal_self_boost  = tb;
    bool    tg  = g_gal_self_ground; g_gal_self_ground = g_bs_gal_self_ground; g_bs_gal_self_ground = tg;
    bool    tn  = g_nn_near_ball;    g_nn_near_ball    = g_bs_nn_near_ball;    g_bs_nn_near_ball    = tn;
    int64   tac = g_nn_action;       g_nn_action       = g_bs_nn_action;       g_bs_nn_action       = tac;
    int64   td  = g_nn_dec_tick;     g_nn_dec_tick     = g_bs_nn_dec_tick;     g_bs_nn_dec_tick     = td;
    int64   tpn = g_gal_pending;     g_gal_pending     = g_bs_gal_pending;     g_bs_gal_pending     = tpn;
    int64   tat = g_gal_apply_tick;  g_gal_apply_tick  = g_bs_gal_apply_tick;  g_bs_gal_apply_tick  = tat;
    int64   tlt = g_gal_last_tick;   g_gal_last_tick   = g_bs_gal_last_tick;   g_bs_gal_last_tick   = tlt;
    int64   tam = g_gal_air_ms;      g_gal_air_ms      = g_bs_gal_air_ms;      g_bs_gal_air_ms      = tam;
    if (!g_bs_nf_ok) bs_nf_reset();
    NnFlags tnf = g_nf; g_nf = g_bs_nf; g_bs_nf = tnf;
    std::unordered_map<uint64, float64> tga = g_gal_air; g_gal_air = g_bs_gal_air; g_bs_gal_air = tga;
}

bool g_bs_last_hb = false;
void bs_track_p2(Me& m2) {
    if (!g_bs_nf_ok) bs_nf_reset();
    uint64 keep = g_nn_car;
    g_nn_car = g_bs_car2;
    NnFlags tnf = g_nf; g_nf = g_bs_nf;
    try { nn_track(m2, now_ms(), g_bs_last_hb); } catch (...) { }
    g_bs_nf = g_nf; g_nf = tnf;
    g_nn_car = keep;
}

void bs_note_applied(Ctl c, bool jump, bool boost, bool hb) {
    std::vector<float64> a = {clamp(c.th, -1.0, 1.0), clamp(c.st, -1.0, 1.0), clamp(c.pi, -1.0, 1.0), clamp(c.ya, -1.0, 1.0),
                              clamp(c.ro, -1.0, 1.0), jump ? 1.0 : 0.0, boost ? 1.0 : 0.0, hb ? 1.0 : 0.0};
    g_bs_gal_applied = a;
    g_bs_nn_prev = a;
}

void bs_phase_offset() {
    if (g_nn_dec_tick < 0 || g_bs_nn_dec_tick < 0) return;
    int64 d = ((g_bs_nn_dec_tick - g_nn_dec_tick) % 8 + 8) % 8;
    if (d != 4) g_bs_nn_dec_tick = g_bs_nn_dec_tick + (4 - d) - 8;
}

void bs_run_brain(Me& m2, Ctl& out) {
    out = ctl0();
    bs_phase_offset();
    uint64 keep = g_nn_car;
    g_nn_car = g_bs_car2;
    bs_brain_swap();
    try { nn_tick(m2, now_ms(), out); } catch (...) { }
    bs_brain_swap();
    g_nn_car = keep;
}

float64 bs_ground_reach(float64 v0, float64 boost, float64 t) {
    if (t <= 0.0) return 0.0;
    float64 v = max(0.0, v0);
    float64 vmax = boost > 5.0 ? 2300.0 : 1410.0;
    float64 a = boost > 5.0 ? 1750.0 : 850.0;
    float64 tb = boost > 5.0 ? boost / BOOST_PER_S : 99.0;
    if (v >= vmax) return v * t;
    float64 ta = (vmax - v) / a;
    if (tb < ta) { ta = tb; vmax = v + a * tb; }
    if (t <= ta) return v * t + 0.5 * a * t * t;
    return v * ta + 0.5 * a * ta * ta + vmax * (t - ta);
}

float64 bs_aerial_need(Me& m, V3 T, float64 tau) {
    V3 g = v3(0.0, 0.0, -650.0);
    V3 v0 = m.v;
    if (m.ground) v0 = vadd(v0, vmul(m.u, 450.0));
    V3 delta = vsub(vsub(vsub(T, m.p), vmul(v0, tau)), vmul(g, 0.5 * tau * tau));
    return 2.0 * vlen(delta) / (tau * tau);
}

float64 bs_intercept(Me& m, int64& out_i) {
    out_i = -1;
    int64 n = g_bpx.size();
    if (n == 0) return 9.0;
    float64 age = static_cast<float64>(now_ms() - g_bp_t) / 1000.0;
    V3 fflat = vnorm(vflat(m.f));
    float64 vf = vdot(m.v, fflat);
    V3 eg = enemy_goal(m.team);
    for (int64 i = 0; i < n; i = i + 6) {
        float64 t = static_cast<float64>(i + 1) * SIM_DT - age;
        if (t < 0.05) continue;
        V3 B = bp_at(i);
        bool ok = false;
        if (B.z < 260.0) {
            V3 d = vflat(vsub(B, m.p));
            float64 dist = max(0.0, vlen(d) - 140.0);
            V3 dn = vnorm(d);
            float64 face = clamp(vdot(fflat, dn), -1.0, 1.0);
            float64 turn = acos(face) * 0.33;
            if (!m.ground) turn = turn + 0.35;
            ok = bs_ground_reach(vf * max(face, 0.0), m.boost, t - turn) >= dist;
        } else if (B.z < 1800.0 && m.boost > 15.0) {
            float64 need = bs_aerial_need(m, B, t);
            ok = need < BOOST_AIR * 0.85 && (need / BOOST_AIR) * t * BOOST_PER_S + 6.0 <= m.boost;
        }
        if (ok) {
            out_i = i;
            float64 ahead = vdot(vsub(m.p, B), vnorm(vflat(vsub(eg, B))));
            float64 pen = ahead > 300.0 ? min(1.2, ahead / 1800.0) : 0.0;
            return t + pen;
        }
    }
    return 6.0;
}

float64 bs_opp_intercept(int64 my_team) {
    if (!valid_ptr(g_ge)) return 9.0;
    uint64 arr = g_g.ru64(g_ge + GE_CARS);
    int64 n = g_g.r32(g_ge + GE_CARS + 8);
    float64 best = 9.0;
    for (int64 k = 0; k < n && k < 8; k = k + 1) {
        uint64 c = g_g.ru64(arr + static_cast<uint64>(k) * 8);
        if (!valid_ptr(c) || car_team(c) == my_team) continue;
        Me o;
        if (!bs_read_me_car(c, o)) continue;
        int64 oi = -1;
        float64 t = bs_intercept(o, oi);
        if (t < best) best = t;
    }
    return best;
}

float64 bs_threat(int64 team, V3& where) {
    float64 own_y = team == 1 ? 5120.0 : -5120.0;
    float64 side = team == 1 ? 1.0 : -1.0;
    int64 n = g_bpx.size();
    for (int64 i = 0; i < n && i < 360; i = i + 4) {
        V3 B = bp_at(i);
        if (B.y * side > own_y * side - 120.0 && abs(B.x) < GOAL_X + 120.0 && B.z < 650.0) {
            where = B;
            return static_cast<float64>(i + 1) * SIM_DT;
        }
    }
    return 99.0;
}

int64 g_bs_flip_t = 0;
void bs_go(Me& m, V3 spot, V3 look, float64 urgency, float64 arrive, Ctl& c, bool& jump, bool& boost, bool& hb) {
    c = ctl0(); jump = false; boost = false; hb = false;
    V3 d = vflat(vsub(spot, m.p));
    float64 dist = vlen(d);
    float64 speed = vlen(vflat(m.v));
    V3 fflat = vnorm(vflat(m.f));
    float64 vf = vdot(m.v, fflat);
    if (!m.ground) {
        recover_orient(m, gv("rc_gain"), c);
        c.th = 1.0;
        return;
    }
    if (dist < arrive) {
        V3 ld = vnorm(vflat(vsub(look, m.p)));
        float64 side = vdot(ld, m.r);
        float64 fwd = vdot(ld, m.f);
        if (speed > 500.0 && fwd < 0.8) { c.th = vf > 0.0 ? -1.0 : 1.0; c.st = side > 0.0 ? 1.0 : -1.0; return; }
        if (fwd < 0.92) {
            c.th = 0.35;
            c.st = side > 0.0 ? 1.0 : -1.0;
            if (fwd < 0.2) hb = true;
        } else {
            c.th = speed > 150.0 ? -0.3 : 0.0;
            c.st = clamp(side * 2.0, -1.0, 1.0);
        }
        return;
    }
    V3 dn = vmul(d, 1.0 / max(dist, 1.0));
    float64 side = vdot(dn, m.r);
    float64 fwd = vdot(dn, m.f);
    c.th = 1.0;
    c.st = clamp(side * 3.0, -1.0, 1.0);
    if (fwd < -0.1) c.st = side > 0.0 ? 1.0 : -1.0;
    if (dist < arrive + 900.0 && vf > dist * 1.6 + 400.0) c.th = 0.0;
    if (m.ground && speed > 950.0 && abs(side) > 0.65 && fwd > 0.0) hb = true;
    float64 want_v = urgency >= 2.0 ? 2300.0 : (urgency >= 1.0 ? 1900.0 : 1400.0);
    if (fwd > 0.85 && dist > arrive + 700.0 && vf < want_v && (urgency >= 1.0 || m.boost > 60.0)) boost = true;
    int64 now = now_ms();
    if (!boost && fwd > 0.95 && abs(side) < 0.1 && dist > 1800.0 && speed > 1150.0 && speed < 2100.0 && now - g_bs_flip_t > 1600) {
        jump = true; c.pi = -1.0; g_bs_flip_t = now;
    }
}

V3 bs_pad_near(V3 from, V3 to, Me& m, bool allow_big, float64 max_detour) {
    g_pad_m.lock();
    std::vector<Pad> pads = g_pads;
    g_pad_m.unlock();
    V3 best = v3(0.0, 0.0, -1.0);
    float64 best_cost = 1e9;
    float64 direct = vlen(vflat(vsub(to, from)));
    for (int64 i = 0; i < pads.size(); i = i + 1) {
        Pad p = pads[i];
        if (p.picked) continue;
        if (p.big && !allow_big) continue;
        V3 pp = v3(p.x, p.y, 17.0);
        float64 via = vlen(vflat(vsub(pp, from))) + vlen(vflat(vsub(to, pp)));
        float64 detour = via - direct;
        if (detour > max_detour) continue;
        float64 cost = detour - (p.big ? 900.0 : 0.0);
        if (cost < best_cost) { best_cost = cost; best = pp; }
    }
    return best;
}

int64 g_bs_aer_jump_t = 0;
int64 g_bs_aer_until  = 0;
V3    g_bs_aer_T      = v3(0.0, 0.0, 0.0);
float64 g_bs_aer_tau  = 0.0;

void bs_aerial_fly(Me& m, V3 T, float64 tau, Ctl& c, bool& jump, bool& boost, bool& hb) {
    c = ctl0(); jump = false; boost = false; hb = false;
    int64 now = now_ms();
    float64 tt = max(tau, 0.05);
    V3 g = v3(0.0, 0.0, -650.0);
    V3 delta = vsub(vsub(vsub(T, m.p), vmul(m.v, tt)), vmul(g, 0.5 * tt * tt));
    V3 dir = vnorm(delta);
    float64 need = 2.0 * vlen(delta) / (tt * tt);
    if (m.ground) {
        jump = true;
        g_bs_aer_jump_t = now;
        c.th = 1.0;
        c.st = clamp(vdot(vnorm(vflat(dir)), m.r) * 3.0, -1.0, 1.0);
        return;
    }
    int64 since = now - g_bs_aer_jump_t;
    if (since < 180) jump = true;
    else if (since < 230) jump = false;
    else if (since < 270 && !m.dj && T.z - m.p.z > 250.0) { jump = true; c.pi = 0.0; c.ya = 0.0; c.ro = 0.0; }
    V3 tu = v3(0.0, 0.0, 1.0);
    if (tau < 0.25) {
        V3 B = vadd(T, vmul(vnorm(vsub(enemy_goal(m.team), T)), BALL_R + 35.0));
        orient(m, vnorm(vsub(B, m.p)), tu, 1.6, c);
        if (tau < 0.08 && vlen(vsub(B, m.p)) < BALL_R + 180.0 && !m.dj && since > 300) {
            jump = true; c.pi = -1.0; c.df = 1.0;
        }
    } else {
        orient(m, dir, tu, 1.6, c);
    }
    float64 face = vdot(m.f, dir);
    boost = face > 0.8 && need > 250.0;
}

const int64 BS_BRAIN  = 0;
const int64 BS_YIELD  = 1;
const int64 BS_AERIAL = 2;
int64   g_bs_role   = BS_BRAIN;
int64   g_bs_role_t = 0;
float64 g_bs_t1 = 9.0; float64 g_bs_t2 = 9.0; float64 g_bs_to = 9.0;
int64   g_bs_i1 = -1; int64 g_bs_i2 = -1; int64 g_bs_calc_f = -1;
V3      g_bs_spot = v3(0.0, 0.0, 17.0);
std::string g_bs_status = "";

bool bs_kickoff_now(V3 pb, V3 vb) {
    return vlen(vb) < 5.0 && abs(pb.x) < 40.0 && abs(pb.y) < 40.0 && pb.z < 130.0;
}

V3 bs_support_spot(Me& m2, Me& m1, V3 pb, bool defending) {
    float64 own_y = m2.team == 1 ? 5120.0 : -5120.0;
    float64 side = m2.team == 1 ? 1.0 : -1.0;
    V3 own_goal = v3(0.0, own_y, 0.0);
    float64 far_x = m1.p.x > pb.x ? -1.0 : 1.0;
    if (defending) {
        V3 back = vadd(pb, vmul(vnorm(vflat(vsub(own_goal, pb))), 2000.0));
        back.x = clamp(back.x + far_x * 500.0, -2600.0, 2600.0);
        float64 lim = abs(own_y) - 350.0;
        if (back.y * side > lim) { back.y = side * lim; back.x = pb.x > 0.0 ? -650.0 : 650.0; }
        back.z = 17.0;
        return back;
    }
    float64 depth = 1500.0 + 500.0 * clamp((pb.y * -side) / 5120.0, 0.0, 1.0);
    V3 sp = v3(clamp(pb.x * 0.35 + far_x * 1300.0, -3300.0, 3300.0), pb.y + side * depth, 17.0);
    sp.y = clamp(sp.y, -4600.0, 4600.0);
    return sp;
}

bool bs_find_finish(Me& m2, float64 t_p1, float64 t_opp, V3& T, float64& tau) {
    if (m2.boost < 30.0) return false;
    int64 n = g_bpx.size();
    float64 age = static_cast<float64>(now_ms() - g_bp_t) / 1000.0;
    float64 side = m2.team == 1 ? 1.0 : -1.0;
    V3 eg = enemy_goal(m2.team);
    for (int64 i = 0; i < n; i = i + 4) {
        float64 t = static_cast<float64>(i + 1) * SIM_DT - age;
        if (t < 0.45 || t > 2.4) continue;
        V3 B = bp_at(i);
        if (B.z < 320.0 || B.z > 1750.0) continue;
        if (B.y * side > 600.0) continue;
        if (t + 0.15 > t_opp) return false;
        V3 C = vsub(B, vmul(vnorm(vsub(eg, B)), BALL_R + 35.0));
        float64 need = bs_aerial_need(m2, C, t);
        if (need > BOOST_AIR * 0.8) continue;
        if ((need / BOOST_AIR) * t * BOOST_PER_S + 8.0 > m2.boost) continue;
        if (t_p1 < t - 0.25 && t_p1 < 1.6) return false;
        T = C; tau = t;
        return true;
    }
    return false;
}

bool bs_committing(Me& m, float64 t, int64 i) {
    if (t > 1.4 || i < 0) return false;
    V3 B = bp_at(i);
    V3 d = vflat(vsub(B, m.p));
    if (vlen(d) < 450.0) return true;
    V3 vfl = vflat(m.v);
    if (vlen(vfl) < 500.0) return false;
    return vdot(vnorm(vfl), vnorm(d)) > 0.75;
}

void bs_set_role(int64 r, int64 now) { if (r != g_bs_role) { g_bs_role = r; g_bs_role_t = now; } }

void bs_coordinate(Me& m2, Ctl& c, bool& jump, bool& boost, bool& hb) {
    int64 now = now_ms();
    bs_run_brain(m2, c);
    jump = c.jump; boost = c.boost; hb = c.hb;
    V3 pb = v3(0.0, 0.0, 0.0); V3 vb = v3(0.0, 0.0, 0.0);
    if (!dr_ball(pb, vb) || !bot_predict(now)) { bs_set_role(BS_BRAIN, now); g_bs_status = "brain"; return; }
    if (bs_kickoff_now(pb, vb)) { bs_set_role(BS_BRAIN, now); g_bs_status = "brain (kickoff)"; return; }
    Me m1;
    if (!(valid_ptr(g_car) && bs_read_me_car(g_car, m1) && m1.team == m2.team)) { bs_set_role(BS_BRAIN, now); g_bs_status = "brain"; return; }

    int64 f = phys_frame();
    if (f != g_bs_calc_f || f < 0) {
        g_bs_calc_f = f;
        g_bs_t1 = bs_intercept(m1, g_bs_i1);
        g_bs_t2 = bs_intercept(m2, g_bs_i2);
        g_bs_to = bs_opp_intercept(m2.team);
    }
    int64 i1 = g_bs_i1; int64 i2 = g_bs_i2;
    float64 t1 = g_bs_t1; float64 t2 = g_bs_t2; float64 to = g_bs_to;

    if (g_bs_role == BS_AERIAL && now < g_bs_aer_until && !m2.ground) {
        float64 tau = static_cast<float64>(g_bs_aer_until - now) / 1000.0;
        bs_aerial_fly(m2, g_bs_aer_T, tau, c, jump, boost, hb);
        bs_note_applied(c, jump, boost, hb);
        g_bs_status = std::format("aerial pass  {:.2f}s", tau);
        return;
    }

    V3 cross = v3(0.0, 0.0, 0.0);
    if (bs_threat(m2.team, cross) < 2.5) { bs_set_role(BS_BRAIN, now); g_bs_status = "brain (defending)"; return; }

    bool p1_commit = bs_committing(m1, t1, i1);
    bool p2_commit = bs_committing(m2, t2, i2);

    if (t1 + 0.1 < t2) {
        V3 T = v3(0.0, 0.0, 0.0); float64 tau = 0.0;
        if (bs_find_finish(m2, t1, to, T, tau)) {
            bs_set_role(BS_AERIAL, now);
            g_bs_aer_T = T;
            g_bs_aer_until = now + static_cast<int64>(tau * 1000.0) + 150;
            bs_aerial_fly(m2, T, tau, c, jump, boost, hb);
            bs_note_applied(c, jump, boost, hb);
            g_bs_status = std::format("aerial pass  {:.2f}s  z {:.0f}", tau, T.z);
            return;
        }
    }

    float64 gap = g_bs_role == BS_YIELD ? 0.1 : 0.3;
    bool yield = p1_commit && t1 + gap < t2 && (p2_commit || g_bs_role == BS_YIELD);
    if (g_bs_role == BS_YIELD && !yield && now - g_bs_role_t < 300 && p1_commit) yield = true;
    if (yield) {
        bs_set_role(BS_YIELD, now);
        float64 side = m2.team == 1 ? 1.0 : -1.0;
        bool defending = to + 0.25 < t1 || (pb.y * side > 0.0 && to < t1 + 0.2);
        g_bs_spot = bs_support_spot(m2, m1, pb, defending);
        bs_go(m2, g_bs_spot, pb, defending ? 1.5 : 1.0, 380.0, c, jump, boost, hb);
        bs_note_applied(c, jump, boost, hb);
        g_bs_status = std::format("yield to mate ({:.2f}s vs {:.2f}s)", t1, t2);
        return;
    }
    bs_set_role(BS_BRAIN, now);
    g_bs_status = std::format("brain  me {:.2f}s  mate {:.2f}s  opp {:.2f}s", t2, t1, to);
}

bool  g_bs_prev_jump = false;
int64 g_bs_jreq = 0; int64 g_bs_jok = 0; int64 g_bs_jpend = -1;
int64 g_bs_freq = 0; int64 g_bs_fok = 0; int64 g_bs_fpend = -1;
int64 g_bs_rreq = 0; int64 g_bs_rok = 0;
int64 g_bs_fr_brain = 0; int64 g_bs_fr_yield = 0; int64 g_bs_fr_aerial = 0;
int64 g_bs_vlast_f = -1;
std::string g_bs_verify = "";

void bs_verify(Me& m2, Ctl c, bool jump) {
    int64 f = phys_frame();
    if (f < 0 || f == g_bs_vlast_f) { g_bs_prev_jump = jump; return; }
    g_bs_vlast_f = f;
    if (g_bs_role == BS_YIELD) g_bs_fr_yield++; else if (g_bs_role == BS_AERIAL) g_bs_fr_aerial++; else g_bs_fr_brain++;
    if (g_bs_jpend >= 0) {
        if (m2.jumped && !m2.ground) { g_bs_jok++; g_bs_jpend = -1; }
        else if (f - g_bs_jpend > 20) g_bs_jpend = -1;
    }
    if (g_bs_fpend >= 0) {
        if (m2.dj || comp_active(g_bs_car2, V_DODGE)) { g_bs_fok++; g_bs_fpend = -1; }
        else if (f - g_bs_fpend > 20) g_bs_fpend = -1;
    }
    if (jump && !g_bs_prev_jump) {
        if (m2.ground) { g_bs_jreq++; g_bs_jpend = f; }
        else if (!m2.dj) { g_bs_freq++; g_bs_fpend = f; }
    }
    if (!m2.ground && abs(c.ro) > 0.9) {
        g_bs_rreq++;
        if (abs(vdot(m2.w, m2.f)) > 1.0) g_bs_rok++;
    }
    g_bs_prev_jump = jump;
    int64 tot = max(static_cast<int64>(1), g_bs_fr_brain + g_bs_fr_yield + g_bs_fr_aerial);
    g_bs_verify = std::format("loop overlaps {}  |  P2 work max {:.1f} ms  |  inputs  jumps {}/{}  flips {}/{}  air roll {}%  |  brain {}%  yield {}%  aerial {}%",
        g_bf_overlap, g_bs_ms_max, g_bs_jok, g_bs_jreq, g_bs_fok, g_bs_freq, g_bs_rreq > 0 ? g_bs_rok * 100 / g_bs_rreq : 0,
        g_bs_fr_brain * 100 / tot, g_bs_fr_yield * 100 / tot, g_bs_fr_aerial * 100 / tot);
}

float64 g_bs_ms_max = 0.0; float64 g_bs_ms_win = 0.0; int64 g_bs_ms_t = 0;
void bs_tick_inner();
void bs_tick() {
    int64 t0 = perf_time();
    bs_tick_inner();
    float64 ms = static_cast<float64>(perf_time() - t0) * 1000.0 / static_cast<float64>(perf_frequency());
    if (ms > g_bs_ms_win) g_bs_ms_win = ms;
    int64 now = now_ms();
    if (now - g_bs_ms_t > 2000) { g_bs_ms_max = g_bs_ms_win; g_bs_ms_win = 0.0; g_bs_ms_t = now; }
}
void bs_tick_inner() {
    if (!S("bs_on") || !bs_helper_up()) {
        if (g_bs_ov_on && valid_ptr(g_bs_pc2)) bs_override_release(g_bs_pc2);
        g_bs_ov_on = false;
        g_bs_status = "";
        return;
    }
    bs_resolve_p2();
    if (g_bs_car2 == 0) { g_bs_ov_on = false; g_bs_status = "no splitscreen P2"; return; }
    if (g_bs_pc2 == g_pc || g_bs_car2 == g_car) { g_bs_ov_on = false; g_bs_status = "P2 not separate yet"; return; }
    Me m2;
    if (!bs_read_me_car(g_bs_car2, m2)) return;
    bs_track_p2(m2);
    Ctl c = ctl0(); bool jump = false; bool boost = false; bool hb = false;
    if (S("bs_diag")) { c.th = 1.0; boost = true; g_bs_status = "diag"; }
    else if (!g_nn_ready) {
        V3 pb = v3(0.0, 0.0, 0.0); V3 vb = v3(0.0, 0.0, 0.0);
        if (dr_ball(pb, vb)) bs_go(m2, pb, pb, 1.0, 0.0, c, jump, boost, hb);
        g_bs_status = "waiting for the brain";
    } else {
        bs_coordinate(m2, c, jump, boost, hb);
    }
    bs_override_write(g_bs_pc2, c, jump, boost, hb);
    bs_verify(m2, c, jump);
    g_bs_last_hb = hb;
    g_bs_ov_on = true;
}

int64 g_ce_dbg = -1;
int32 g_ce_dbg_state = -2;
std::string g_ce_dbg_st = "";
void ce_log_state() {
    if (g_ce_dbg < 0) g_ce_dbg = file_read("odpi_dev.txt").size() > 0 ? 1 : 0;
    if (g_ce_dbg != 1 || !g_attached || !valid_ptr(g_ge)) return;
    int32 si = g_g.r32(g_ge + GE_STATE_NAME);
    if (si == g_ce_dbg_state) return;
    g_ce_dbg_state = si;
    if (name_of(g_g.ru64(g_base + RVA_GNAMES), si) != "PostGoalScored") return;
    println(std::format("cel: game state '{}' | car {} | autopilot setting {} toggled {} | celebrations {}", name_of(g_g.ru64(g_base + RVA_GNAMES), si), valid_ptr(g_car), S("nn_on"), g_nn_toggled, S("nn_cele")));
}

void bot_frame() {
    ce_log_state();
    if (!g_attached || !valid_ptr(g_car) || !valid_ptr(g_pc)) { g_bot_active = false; g_ov_on = false; g_bt_on = false; return; }
    bs_tick();
    int64 now = now_ms();
    bool k_demo = S("dm_on") && key_held("dm_key");
    bool k_ab = S("ab_on") && key_held("ab_key");
    bool k_st = S("st_on") && key_held("st_key");
    bool k_ad = S("ad_on") && key_held("ad_key");
    bool k_sf = S("sf_on") && key_held("sf_key");
    bool k_hf = S("hf_on") && key_held("hf_key");
    bool k_rc = S("rc_on") && (S("rc_always") || key_held("rc_key"));
    bool k_wd = S("wd_on") && key_held("wd_key");
    bool k_nn_raw = S("nn_on") && key_held("nn_key");
    if (S("nn_toggle")) { if (k_nn_raw && !g_nn_prev_key) g_nn_toggled = !g_nn_toggled; }
    else g_nn_toggled = false;
    g_nn_prev_key = k_nn_raw;
    bool k_nn = S("nn_on") && (S("nn_toggle") ? g_nn_toggled : k_nn_raw);
    Me m;
    if (!read_me(m)) { ov_release(); g_bot_active = false; return; }
    if (m.ground) g_air_since = 0; else if (g_air_since == 0) g_air_since = now;
    g_nn_car = g_car;
    nn_track(m, now, g_ov_on ? g_nn_prev[7] > 0.5 : user_hb());
    if (valid_ptr(g_ge)) {
        uint64 sb = g_g.ru64(g_g.ru64(g_ge + GE_BALLS));
        if (valid_ptr(sb)) style_goal(g_g.rf32(sb + RB_STATE + 0x14), m.team, nn_clock(now));
    }

    if (k_sf && !g_prev_sf && sq_kind == 0 && m.ground) { sq_kind = 1; sq_t0 = now; sq_t1 = 0; sq_dir = gb("sf_right") ? 1.0 : -1.0; }
    if (k_hf && !g_prev_hf && sq_kind == 0 && m.ground) { sq_kind = 2; sq_t0 = now; sq_f0 = m.f; }
    g_prev_sf = k_sf; g_prev_hf = k_hf;
    if (g_prev_dj && !m.dj && m.p.z > 250.0) { g_reset_t = now; g_reset_count++; }
    g_prev_dj = m.dj;
    if ((sq_kind == 1 && !k_sf) || (sq_kind == 2 && !k_hf)) sq_kind = 0;

    Ctl c = ctl0();
    std::string st = "";
    int64 kind = -1;
    if (k_demo) { st = demo_tick(m, now, c); kind = 10; }
    else if (sq_kind != 0) { st = seq_tick(m, now, c); kind = 20 + sq_kind; g_bt_on = false; }
    else if (k_ab || k_st || k_ad) {
        int64 want = k_ad ? 2 : (k_st ? 1 : 0);
        if (g_last_kind != want) ab_reset();
        aerial_tick(m, want, now, c);
        st = bot_state_get();
        kind = want;
    } else if (k_nn && S("nn_sfko") && ko_tick(m, c, st)) {
        kind = 42;
        g_bt_on = false;
    } else if (k_nn && S("nn_cele") && celebrate_active(m, now)) {
        st = celebrate_tick(m, now, c);
        kind = 41;
        if (g_ce_dbg == 1 && st != g_ce_dbg_st) { g_ce_dbg_st = st; println(std::format("cel: {} | scored by us {} | ball y {:.0f} team {}", st, g_ce_ours, g_ce_last_by, m.team)); }
        g_bt_on = false;
    } else if (k_nn && rp_tick(m, now, c, st)) {
        kind = 45;
        g_bt_on = false;
    } else if (k_nn && S("nn_double") && nn_double_tick(m, now, c, st)) {
        kind = 43;
        g_bt_on = false;
    } else if (k_nn && S("nn_breezi") && nn_breezi_tick(m, now, c, st)) {
        kind = 44;
        g_bt_on = false;
    } else if (k_nn) {
        st = nn_tick(m, now, c);
        kind = 40;
        g_bt_on = false;
        if (!g_nn_ready) c = ctl_user();
    } else if ((k_rc || k_wd) && !m.ground && g_air_since != 0 && now - g_air_since > 180) {
        st = recovery_tick(m, k_wd, now, c);
        kind = 30;
        g_bt_on = false;
    }
    if (kind < 0 && S("dd_on") && dd_tick(m, now, c)) { st = "demo dodge"; kind = 50; g_bt_on = false; }
    if (kind > 2) ab_reset();
    if (kind != 40) {
        g_nn_action = -1; g_nn_dec_tick = -1; g_gal_pending = -1; g_gal_last_tick = -1;
        if (kind > 40) {
            g_gal_applied[0] = c.th; g_gal_applied[1] = c.st; g_gal_applied[2] = c.pi; g_gal_applied[3] = c.ya; g_gal_applied[4] = c.ro;
            g_gal_applied[5] = c.jump ? 1.0 : 0.0; g_gal_applied[6] = c.boost ? 1.0 : 0.0; g_gal_applied[7] = c.hb ? 1.0 : 0.0;
        } else for (int64 k = 0; k < 8; k++) g_gal_applied[k] = 0.0;
    }
    if (m.ground) g_wd_phase = 0;
    g_last_kind = kind;
    if (kind < 0) {
        ab_reset();
        ov_release();
        sample_user();
        g_bot_active = false;
        g_bt_on = false;
        bot_state_set("idle");
        return;
    }
    tm_record(m, kind, st, c);
    ov_write(c);
    g_bot_active = true;
    bot_state_set(st);
}

void bot_routine(int64 data) {
    if (!g_bf_m.try_lock()) { g_bf_overlap++; return; }
    int64 t0 = now_ms();
    while (now_ms() - t0 < 12) {
        try { bot_frame(); } catch (...) { dbg_err = "bot: exception"; }
        sleep_us(300);
    }
    g_bf_m.unlock();
}

bool g_had_eng = false;
int64 g_attach_problem = 0;
int64 g_noeng_since = 0;
std::string g_rva_msg = "";
int64 g_rva_scan_t = -100000;
int64 g_off_try_t = -100000;
uint64 buf_u64(std::vector<uint8>& v, int64 o) {
    uint64 r = 0;
    for (int64 i = 7; i >= 0; i--) r = (r << 8) | static_cast<uint64>(v[o + i]);
    return r;
}
std::string cls_name(uint64 gn, uint64 o) { return name_of(gn, g_g.r32(g_g.ru64(o + O_CLASS) + O_NAME)); }
bool rva_check(uint64 b) {
    uint64 gn = g_g.ru64(b + RVA_GNAMES);
    uint64 go = g_g.ru64(b + RVA_GOBJECTS);
    int32 no = g_g.r32(b + RVA_GOBJECTS + 8);
    if (!valid_ptr(gn) || !valid_ptr(go) || no < 50000 || no > 5000000) return false;
    if (name_of(gn, 0) != "None") return false;
    uint64 eng = g_g.ru64(b + RVA_GENGINE);
    return valid_ptr(eng) && cls_name(gn, eng).find("GameEngine") >= 0;
}
bool rva_scan(uint64 b) {
    uint64 nt = b + static_cast<uint64>(g_g.r32(b + 0x3C));
    int64 nsec = g_g.ru16(nt + 6);
    uint64 sec = nt + 0x18 + static_cast<uint64>(g_g.ru16(nt + 0x14));
    uint64 d_rva = 0; uint64 d_size = 0;
    for (int64 i = 0; i < nsec && i < 64; i++) {
        uint64 sh = sec + static_cast<uint64>(i) * 0x28;
        if (g_g.ru8(sh) == 0x2E && g_g.ru8(sh + 1) == 0x64 && g_g.ru8(sh + 2) == 0x61 && g_g.ru8(sh + 3) == 0x74 && g_g.ru8(sh + 4) == 0x61) {
            d_size = g_g.ru32(sh + 8); d_rva = g_g.ru32(sh + 0xC);
        }
    }
    if (d_rva == 0 || d_size < 0x1000 || d_size > 0x10000000) { g_rva_msg = "no .data section"; return false; }
    std::vector<uint8> buf;
    buf.resize(static_cast<int64>(d_size));
    for (uint64 off = 0; off < d_size; off += 0x10000) {
        uint64 n = d_size - off;
        if (n > 0x10000) n = 0x10000;
        if (!g_g.rvm(b + d_rva + off, reinterpret_cast<void*>(reinterpret_cast<uint64>(&buf[0]) + off), static_cast<int64>(n))) {
            for (uint64 k = 0; k < n; k++) buf[static_cast<int64>(off + k)] = 0;
        }
    }
    uint64 f_gn = 0; uint64 gn = 0;
    std::vector<uint64> big;
    for (int64 o = 0; o + 16 <= static_cast<int64>(d_size); o += 8) {
        uint64 p = buf_u64(buf, o);
        if (!valid_ptr(p)) continue;
        uint64 cm = buf_u64(buf, o + 8);
        int64 n = static_cast<int64>(cm & 0xFFFFFFFF); int64 mx = static_cast<int64>(cm >> 32);
        if (n < 50000 || n > 5000000 || mx < n || mx > 5000000) continue;
        if (f_gn == 0 && name_of(p, 0) == "None" && name_of(p, 1).size() > 0) { f_gn = d_rva + static_cast<uint64>(o); gn = p; }
        else big.push_back(d_rva + static_cast<uint64>(o));
    }
    if (f_gn == 0) { g_rva_msg = "name table not found"; return false; }
    uint64 f_go = 0;
    for (int64 i = 0; i < big.size() && f_go == 0; i++) {
        uint64 arr = g_g.ru64(b + big[i]);
        int64 good = 0;
        for (int64 k = 0; k < 16; k++) {
            uint64 o = g_g.ru64(arr + static_cast<uint64>(k) * 8);
            if (valid_ptr(o) && valid_ptr(g_g.ru64(o + O_CLASS)) && name_of(gn, g_g.r32(o + O_NAME)).size() > 0) good++;
        }
        if (good >= 12) f_go = big[i];
    }
    if (f_go == 0) { g_rva_msg = "object table not found"; return false; }
    uint64 go = g_g.ru64(b + f_go);
    int32 no = g_g.r32(b + f_go + 8);
    std::vector<uint64> ob = g_g.read_pointer_array(go, no, 0);
    std::unordered_map<uint64, bool> is_eng;
    uint64 eng = 0;
    for (int64 i = 0; i < no && eng == 0; i++) {
        uint64 o = ob[i];
        if (!valid_ptr(o)) continue;
        uint64 c = g_g.ru64(o + O_CLASS);
        if (!is_eng.contains(c)) is_eng[c] = name_of(gn, g_g.r32(c + O_NAME)) == "GameEngine_TA";
        if (is_eng[c] && name_of(gn, g_g.r32(o + O_NAME)).find("Default__") != 0) eng = o;
    }
    if (eng == 0) { g_rva_msg = "game engine not found (still loading?)"; return false; }
    uint64 f_eng = 0;
    g_eng_cands.clear();
    for (int64 o = 0; o + 8 <= static_cast<int64>(d_size); o += 8) if (buf_u64(buf, o) == eng) g_eng_cands.push_back(d_rva + static_cast<uint64>(o));
    for (int64 i = 0; i < g_eng_cands.size(); i++) if (g_eng_cands[i] == RVA_GENGINE) f_eng = RVA_GENGINE;
    if (f_eng == 0 && g_eng_cands.size() > 0) f_eng = g_eng_cands[g_eng_cands.size() - 1];
    if (f_eng == 0) { g_rva_msg = "engine pointer not found"; return false; }
    RVA_GNAMES = f_gn; RVA_GOBJECTS = f_go; RVA_GENGINE = f_eng;
    g_rva_msg = std::format("offsets found: names +0x{:x} objects +0x{:x} engine +0x{:x}", f_gn, f_go, f_eng);
    println("[odyssey] " + g_rva_msg);
    return true;
}

bool attach_game() {
    g_g = ref_process(PROCESS);
    if (!g_g.alive()) { g_attach_problem = 1; return false; }
    uint64 b = g_g.base_address();
    if (b == 0 || g_g.ru16(b) != 0x5A4D) { g_attach_problem = 2; return false; }
    uint64 isz = static_cast<uint64>(g_g.ru32(b + static_cast<uint64>(g_g.ru32(b + 0x3C)) + 0x50));
    g_img_size = isz >= 0x1000000 && isz <= 0x40000000 ? isz : 0x8000000;
    if (!rva_check(b)) {
        int64 now = get_tickcount64();
        if (now - g_rva_scan_t < 8000) { g_attach_problem = 4; return false; }
        g_rva_scan_t = now;
        if (!rva_scan(b)) { g_attach_problem = 4; println("[odyssey] offset scan: " + g_rva_msg); return false; }
    }
    if (g_off_base != b) {
        int64 t = get_tickcount64();
        if (t - g_off_try_t < 8000) { g_attach_problem = 4; return false; }
        if (!resolve_offsets(b)) { g_off_try_t = t; g_attach_problem = 4; return false; }
        g_off_base = b;
    }
    g_attach_problem = 0; g_noeng_since = 0; g_had_eng = false;
    g_base = b;
    g_pid = g_g.pid();
    g_attached = true;
    return true;
}
uint64 g_eng_ok = 0;
bool eng_good(uint64 e) {
    if (!valid_ptr(e)) return false;
    if (e == g_eng_ok) return true;
    uint64 gn = g_g.ru64(g_base + RVA_GNAMES);
    if (!valid_ptr(gn) || cls_name(gn, e).find("GameEngine") < 0) return false;
    g_eng_ok = e;
    return true;
}
void resolve_ptrs() {
    uint64 eng = g_g.ru64(g_base + RVA_GENGINE);
    if (!eng_good(eng)) {
        for (int64 i = 0; i < g_eng_cands.size(); i++) {
            uint64 e2 = g_g.ru64(g_base + g_eng_cands[i]);
            if (eng_good(e2)) { RVA_GENGINE = g_eng_cands[i]; eng = e2; println(std::format("[odyssey] engine pointer switched to +0x{:x}", RVA_GENGINE)); break; }
        }
        if (!eng_good(eng)) eng = 0;
    }
    if (!valid_ptr(eng)) {
        if (g_noeng_since == 0) g_noeng_since = get_tickcount64();
        else {
            int64 gap = get_tickcount64() - g_noeng_since;
            if ((!g_had_eng && gap > 8000) || gap > 45000) g_attach_problem = 3;
        }
    } else { g_noeng_since = 0; g_had_eng = true; if (g_attach_problem == 3) g_attach_problem = 0; }
    uint64 lp = valid_ptr(eng) ? g_g.ru64(g_g.ru64(eng + ENG_GAMEPLAYERS)) : 0;
    uint64 pc = valid_ptr(lp) ? g_g.ru64(lp + LP_ACTOR) : 0;
    if (!is_pc_obj(pc)) pc = 0;
    uint64 car = 0; uint64 cam = 0; uint64 ge = 0;
    if (valid_ptr(pc)) {
        cam = g_g.ru64(pc + PC_CAMERA);
        uint64 cls = g_g.ru64(pc + O_CLASS);
        if (valid_ptr(cls) && g_g.r32(cls + 0x90) >= PCTA_SIZE) {
            car = g_g.ru64(pc + PCTA_CAR);
            if (valid_ptr(car)) ge = g_g.ru64(car + CAR_GAMEEVENT);
        }
    }
    g_pc = pc; g_cam = cam;
    g_car = valid_ptr(car) ? car : 0;
    g_ge = valid_ptr(ge) ? ge : 0;
}

std::string LIVE_URL = "https://odyssey-live.odyssey-live-worker.workers.dev/status";
const std::string LIVE_VERSION = "0.8";
mutex g_live_m;
std::string g_live_payload = "";
std::string g_live_state = "";
std::string g_live_sent_state = "";
int64 g_live_sent_t = 0;
int64 g_live_collect_t = 0;
std::string g_live_status = "";

uint64 ds_table(const std::string& name) {
    if (!mx_store_ok()) { if (!mx_find()) return 0; }
    uint64 gn = g_g.ru64(g_base + RVA_GNAMES);
    int32 nt = g_g.r32(g_mx_store + DS_TABLES + 8);
    uint64 tb = g_g.ru64(g_mx_store + DS_TABLES);
    for (int64 t = 0; t < nt && t < 2000; t++) {
        uint64 T = tb + static_cast<uint64>(t) * 0x80;
        if (name_of(gn, g_g.r32(T)) == name) return T;
    }
    return 0;
}
int64 ds_col(uint64 T, const std::string& col) {
    uint64 gn = g_g.ru64(g_base + RVA_GNAMES);
    uint64 cols = g_g.ru64(T + 8);
    int32 nc = g_g.r32(T + 0x10);
    for (int64 k = 0; k < nc && k < 400; k++) if (name_of(gn, g_g.r32(cols + static_cast<uint64>(k) * 0xC + 4)) == col) return k;
    return -1;
}
uint64 ds_cell(uint64 T, int64 row, int64 col) {
    if (T == 0 || col < 0 || row >= g_g.r32(T + 0x20)) return 0;
    uint64 rows = g_g.ru64(T + 0x18);
    uint64 vals = g_g.ru64(rows + static_cast<uint64>(row) * 0x18);
    return valid_ptr(vals) ? vals + static_cast<uint64>(col) * 0x28 : 0;
}
bool ds_bool(uint64 T, int64 row, const std::string& col) { uint64 c = ds_cell(T, row, ds_col(T, col)); return c != 0 && (g_g.ru32(c + 4) & 1) != 0; }
int64 ds_int(uint64 T, int64 row, const std::string& col) { uint64 c = ds_cell(T, row, ds_col(T, col)); return c != 0 ? static_cast<int64>(g_g.r32(c + 0xC)) : 0; }
std::string ds_str(uint64 T, int64 row, const std::string& col) { uint64 c = ds_cell(T, row, ds_col(T, col)); return c != 0 ? read_fstring(c + 0x10) : ""; }

std::string json_str(const std::string& s) {
    std::string o = "\"";
    for (int64 i = 0; i < s.size() && i < 48; i++) {
        int64 ch = static_cast<int64>(s[i]) & 0xFF;
        if (ch == 34 || ch == 92) { o += "\\"; o += chr(ch); }
        else if (ch >= 32 && ch < 127) o += chr(ch);
    }
    return o + "\"";
}

std::vector<uint64> LIVE_STAT_OFF = {0x47c, 0x484, 0x488, 0x48c, 0x490, 0xa08};
std::vector<std::string> LIVE_STAT_KEY = {"g", "a", "sv", "sh", "dm", "fr"};
uint64 g_live_ge = 0;
int64 g_live_secs = 0;
int64 g_live_auto_secs = 0;

std::string live_lobby_mmr(int64 pl, int64 my_team) {
    float64 sum[2] = {0.0, 0.0}; int64 n[2] = {0, 0};
    uint64 pa = g_g.ru64(g_ge + GE_PRIS);
    int32 pn = g_g.r32(g_ge + GE_PRIS + 8);
    for (int64 i = 0; i < pn && i < 16; i++) {
        uint64 p = g_g.ru64(pa + static_cast<uint64>(i) * 8);
        if (!valid_ptr(p)) continue;
        uint64 tm = g_g.ru64(p + PRI_TEAM);
        if (!valid_ptr(tm)) continue;
        int64 t = g_g.r32(tm + TEAM_INDEX);
        if (t < 0 || t > 1) continue;
        MmrEntry me;
        if (!mmr_lookup(uid_key(p + PRI_UNIQUEID), pl, me)) continue;
        sum[t] += mmr_value(me); n[t] += 1;
    }
    int64 mine = n[my_team == 1 ? 1 : 0] > 0 ? static_cast<int64>(sum[my_team == 1 ? 1 : 0] / n[my_team == 1 ? 1 : 0] + 0.5) : -1;
    int64 them = n[my_team == 1 ? 0 : 1] > 0 ? static_cast<int64>(sum[my_team == 1 ? 0 : 1] / n[my_team == 1 ? 0 : 1] + 0.5) : -1;
    return std::format(",\"tm\":{},\"om\":{}", mine, them);
}

int64 g_live_match_t = 0;
int64 g_live_team = 0;
std::string g_live_head = "";
std::string g_live_tail = "";

std::string live_score(uint64 ge, uint64 ti, int64 team) {
    int64 s0 = ds_int(ti, 0, "Score"); int64 s1 = ds_int(ti, 1, "Score");
    return std::format(",\"my\":{},\"opp\":{},\"time\":{},\"ot\":{}", team == 1 ? s1 : s0, team == 1 ? s0 : s1,
        ds_int(ge, 0, "TimeRemaining"), ds_bool(ge, 0, "bOverTime") ? "true" : "false");
}

void live_collect(int64 now) {
    if (now - g_live_collect_t < 1000) return;
    g_live_collect_t = now;
    if (!S("live_on")) { g_live_m.lock(); g_live_payload = ""; g_live_state = ""; g_live_m.unlock(); return; }
    std::string user = get_username();
    if (user.size() == 0) return;
    std::string state = "menu";
    std::string extra = "";
    if (valid_ptr(g_ge) && valid_ptr(g_car)) {
        uint64 c = g_g.ru64(g_car + O_CLASS);
        bool fp = name_of(g_g.ru64(g_base + RVA_GNAMES), g_g.r32(c + O_NAME)) == "Car_Freeplay_TA";
        state = fp ? "freeplay" : "match";
        if (!fp) {
            uint64 ge = ds_table("GameEvent");
            uint64 ti = ds_table("TeamInfo");
            int64 team = car_team(g_car);
            int64 s0 = ds_int(ti, 0, "Score"); int64 s1 = ds_int(ti, 1, "Score");
            int64 maxp = ds_int(ge, 0, "MaxPlayers");
            bool ranked = ds_bool(ge, 0, "bRankedMatch");
            std::string rank = ""; int64 mmr = -1;
            if (ranked) {
                int64 pl = maxp <= 2 ? 10 : (maxp <= 4 ? 11 : 13);
                uint64 pri = g_g.ru64(g_car + V_PRI);
                MmrEntry me;
                if (valid_ptr(pri) && mmr_lookup(uid_key(pri + PRI_UNIQUEID), pl, me)) { mmr = static_cast<int64>(mmr_value(me) + 0.5); rank = rank_short(me.tier, me.div); }
            }
            bool auto_on = g_bot_active && g_last_kind == 40;
            if (g_ge != g_live_ge) { g_live_ge = g_ge; g_live_secs = 0; g_live_auto_secs = 0; }
            g_live_secs++;
            if (auto_on) g_live_auto_secs++;
            std::string head = std::format(",\"playlist\":{},\"ranked\":{},\"bots\":{}",
                json_str(ds_str(ge, 0, "PlaylistName")), ranked ? "true" : "false", ds_bool(ge, 0, "bIsBotMatch") ? "true" : "false");
            std::string tail = std::format(",\"size\":{},\"mmr\":{},\"rank\":{},\"auto\":{}", maxp / 2, mmr, json_str(rank), auto_on ? "true" : "false");
            uint64 mp = g_g.ru64(g_car + V_PRI);
            if (valid_ptr(mp)) {
                for (int64 k = 0; k < LIVE_STAT_OFF.size(); k++) tail += std::format(",\"{}\":{}", LIVE_STAT_KEY[k], g_g.r32(mp + LIVE_STAT_OFF[k]));
            }
            tail += std::format(",\"ap\":{}", g_live_secs > 0 ? g_live_auto_secs * 100 / g_live_secs : 0);
            if (ranked) tail += live_lobby_mmr(maxp <= 2 ? 10 : (maxp <= 4 ? 11 : 13), team);
            extra = head + live_score(ge, ti, team) + tail;
            g_live_match_t = now; g_live_team = team; g_live_head = head; g_live_tail = tail;
        } else g_live_match_t = 0;
    } else if (g_live_match_t > 0 && now - g_live_match_t < 30000 && g_live_head.size() > 0) {
        state = "match";
        extra = g_live_head + live_score(ds_table("GameEvent"), ds_table("TeamInfo"), g_live_team) + g_live_tail;
    }
    std::string p = std::format("{{\"v\":{},\"user\":{},\"state\":{}{}}}", json_str(LIVE_VERSION), json_str(user), json_str(state), extra);
    g_live_m.lock(); g_live_payload = p; g_live_state = state; g_live_m.unlock();
}

void live_routine(int64 data) {
    sleep_us(200000);
    if (!S("live_on") || LIVE_URL.size() == 0) return;
    int64 now = get_tickcount64();
    g_live_m.lock();
    std::string p = g_live_payload; std::string st = g_live_state;
    g_live_m.unlock();
    if (p.size() == 0) { g_live_sent_state = ""; return; }
    bool changed = st != g_live_sent_state;
    bool due = st == "match" && now - g_live_sent_t >= 5000;
    if (!changed && !due) return;
    http_response_t r = http_post(LIVE_URL, "application/json", p, 5000);
    g_live_sent_t = now;
    g_live_sent_state = st;
    if (r.status == 0) g_live_status = "live: can't reach the server (allow network access)";
    else if (!r.ok()) g_live_status = std::format("live: server said {}", r.status);
    else g_live_status = st == "match" ? "live: sharing this match" : "live: on, shows up in Discord during matches";
}

const std::string CLIP_URL = "https://odyssey-live.odyssey-live-worker.workers.dev/clip";
const std::string CLIP_DIR = "clips";
const int64 VK_F13 = 0x7C;
const int64 CLIP_MAX_BYTES = 40 * 1024 * 1024;
const int64 CL_GOALS = 0; const int64 CL_SAVES = 1; const int64 CL_DEMOS = 2; const int64 CL_EPIC = 4;
const int64 CL_AERIAL = 5; const int64 CL_BICYCLE = 6; const int64 CL_RESETS = 7; const int64 CL_CROSSBAR = 8;

mutex g_cl_m;
uint64 g_cl_pri = 0;
std::vector<int64> g_cl_prev;
std::vector<int64> g_cl_last_t;
int64 g_cl_t = 0;
int64 g_cl_ceiling_t = -100000;
std::vector<int64> g_cl_bt;
std::vector<float64> g_cl_bv;
int64 g_cl_last_clip_t = -100000;
int64 g_cl_press_at = 0;
std::string g_cl_kind = "";
std::string g_cl_meta = "";
bool g_cl_special = false;
int64 g_cl_link_at = 0;
std::string g_cl_status = "";
std::string g_cl_toast = "";
int64 g_cl_clips = 0;

std::vector<std::string> clip_files() {
    std::vector<std::string> out;
    std::vector<std::string> names = std::filesystem::dir_list(CLIP_DIR);
    for (int64 i = 0; i < names.size(); i++) {
        std::string n = names[i];
        if (n.size() < 5) continue;
        std::string e = n.substr(n.size() - 4, 4);
        if (e == ".mp4" || e == ".MP4" || e == ".Mp4") out.push_back(n);
    }
    return out;
}

void clip_say(const std::string& s, bool toast_it) {
    g_cl_m.lock();
    g_cl_status = s;
    if (toast_it) g_cl_toast = s;
    g_cl_m.unlock();
}

float64 clip_top_speed(int64 now, int64 window_ms) {
    float64 top = 0.0;
    for (int64 i = 0; i < g_cl_bt.size(); i++) if (now - g_cl_bt[i] <= window_ms && g_cl_bv[i] > top) top = g_cl_bv[i];
    return top;
}

void clip_service(int64 now) {
    if (now - g_cl_t < 30) return;
    g_cl_t = now;
    if (!S("cl_on") || !valid_ptr(g_car) || !valid_ptr(g_ge)) { g_cl_pri = 0; return; }
    uint64 pri = g_g.ru64(g_car + V_PRI);
    if (!valid_ptr(pri)) return;

    if ((g_g.ru32(g_car + V_FLAGS) & 0x10u) != 0 && g_g.rf32(g_car + RB_STATE + 0x18) > 1900.0) g_cl_ceiling_t = now;
    uint64 ba = g_g.ru64(g_ge + GE_BALLS);
    if (valid_ptr(ba) && g_g.r32(g_ge + GE_BALLS + 8) > 0) {
        uint64 b = g_g.ru64(ba);
        if (valid_ptr(b)) {
            float64 vx = g_g.rf32(b + RB_STATE + 0x1C); float64 vy = g_g.rf32(b + RB_STATE + 0x20); float64 vz = g_g.rf32(b + RB_STATE + 0x24);
            g_cl_bt.push_back(now); g_cl_bv.push_back(sqrt(vx * vx + vy * vy + vz * vz));
            if (now - g_cl_bt[0] > 2500) {
                std::vector<int64> nt; std::vector<float64> nv;
                for (int64 i = 0; i < g_cl_bt.size(); i++) if (now - g_cl_bt[i] <= 2500) { nt.push_back(g_cl_bt[i]); nv.push_back(g_cl_bv[i]); }
                g_cl_bt = nt; g_cl_bv = nv;
            }
        }
    }

    std::vector<int64> cur;
    for (int64 k = 0; k < CL_OFF.size(); k++) cur.push_back(static_cast<int64>(g_g.r32(pri + CL_OFF[k])));
    if (pri != g_cl_pri || g_cl_prev.size() != cur.size()) {
        g_cl_pri = pri; g_cl_prev = cur;
        g_cl_last_t.clear();
        for (int64 k = 0; k < cur.size(); k++) g_cl_last_t.push_back(-100000);
        return;
    }
    for (int64 k = 0; k < cur.size(); k++) if (cur[k] > g_cl_prev[k] && cur[k] - g_cl_prev[k] < 5) g_cl_last_t[k] = now;
    bool goal = cur[CL_GOALS] > g_cl_prev[CL_GOALS];
    bool epic = cur[CL_EPIC] > g_cl_prev[CL_EPIC];
    bool save = cur[CL_SAVES] > g_cl_prev[CL_SAVES];
    bool demo = cur[CL_DEMOS] > g_cl_prev[CL_DEMOS];
    g_cl_prev = cur;
    if (!goal && !epic && !save && !demo) return;

    uint64 ge = ds_table("GameEvent");
    bool ot = ds_bool(ge, 0, "bOverTime");
    int64 left = ds_int(ge, 0, "TimeRemaining");
    float64 kmh = clip_top_speed(now, 2000) * 0.036;
    std::string kind = "";
    bool special = true;
    if (goal) {
        if (now - g_cl_last_t[CL_RESETS] < 6000) kind = "flip reset goal";
        else if (now - g_cl_ceiling_t < 5000 && now - g_cl_last_t[CL_AERIAL] < 3000) kind = "ceiling shot";
        else if (now - g_cl_last_t[CL_BICYCLE] < 3000) kind = "bicycle goal";
        else if (ot) kind = "overtime winner";
        else if (left <= 3) kind = "last-second goal";
        else if (kmh >= 130.0) kind = "rocket";
        else if (now - g_cl_last_t[CL_AERIAL] < 3000) kind = "aerial goal";
        else if (now - g_cl_last_t[CL_CROSSBAR] < 3000) kind = "crossbar in";
        else { kind = "goal"; special = false; }
        if (!special && !S("cl_all")) return;
    } else if (epic) kind = "epic save";
    else if (save && S("cl_saves")) { kind = "save"; special = false; }
    else if (demo && S("cl_demos")) { kind = "demo"; special = false; }
    if (kind.size() == 0) return;
    if (now - g_cl_last_clip_t < 8000) return;
    g_cl_last_clip_t = now;

    uint64 ti = ds_table("TeamInfo");
    int64 team = car_team(g_car);
    int64 s0 = ds_int(ti, 0, "Score"); int64 s1 = ds_int(ti, 1, "Score");
    std::string meta = std::format("{{\"kind\":{},\"speed\":{},\"my\":{},\"opp\":{},\"playlist\":{},\"auto\":{},\"v\":{}}}",
        json_str(kind), static_cast<int64>(kmh + 0.5), team == 1 ? s1 : s0, team == 1 ? s0 : s1,
        json_str(ds_str(ge, 0, "PlaylistName")), (g_bot_active && g_last_kind == 40) ? "true" : "false", json_str(LIVE_VERSION));
    g_cl_m.lock();
    g_cl_press_at = now + (goal ? 2500 : 1800);
    g_cl_kind = kind; g_cl_meta = meta; g_cl_special = special;
    g_cl_m.unlock();
}

void clip_upload(const std::string& kind, const std::string& meta, const std::vector<std::string>& before) {
    std::string f = "";
    for (int64 i = 0; i < 40 && f.size() == 0; i++) {
        sleep_us(500000);
        std::vector<std::string> now_files = clip_files();
        for (int64 j = 0; j < now_files.size(); j++) {
            bool old = false;
            for (int64 k = 0; k < before.size(); k++) if (before[k] == now_files[j]) old = true;
            if (!old) f = now_files[j];
        }
    }
    if (f.size() == 0) { clip_say("clip saved, but not posted: no new clip in the clips folder (set OBS's recording path to it)", true); return; }
    std::string path = CLIP_DIR + "/" + f;
    int64 last = -1;
    for (int64 i = 0; i < 30; i++) {
        int64 s = std::filesystem::file_size(path);
        if (s > 0 && s == last) break;
        last = s;
        sleep_us(500000);
    }
    if (last > CLIP_MAX_BYTES) { clip_say(std::format("not posted: clip is {} MB, the limit is 40 (lower OBS quality or buffer length)", last / 1048576), true); return; }
    std::vector<uint8> bytes = std::filesystem::file_read_bytes(path);
    if (bytes.size() < 65536) { clip_say("not posted: couldn't read the clip file", true); return; }
    std::string user = get_username();
    if (user.size() == 0) { clip_say("not posted: no Perception username", true); return; }
    std::unordered_map<std::string, std::string> h;
    h["X-Od-User"] = user;
    h["X-Od-Meta"] = meta;
    clip_say("uploading " + kind + "...", false);
    http_response_t r = http_post(CLIP_URL, "video/mp4", bytes, h, 180000);
    if (r.status == 0) clip_say("not posted: can't reach the server (allow network access)", true);
    else if (r.status == 429) clip_say("not posted: " + r.body, true);
    else if (!r.ok()) clip_say(std::format("not posted: server said {}", r.status), true);
    else clip_say(kind + " sent to the Odyssey Discord (staff approve it for #highlights)", true);
}

void clip_routine(int64 data) {
    sleep_us(100000);
    int64 now = get_tickcount64();
    if (g_cl_link_at > 0 && now >= g_cl_link_at) {
        g_cl_link_at = 0;
        win_key_press(VK_F13, 80);
        clip_say("sent the clip key: OBS's Save Replay box should now say F13", true);
        return;
    }
    g_cl_m.lock();
    int64 at = g_cl_press_at; std::string kind = g_cl_kind; std::string meta = g_cl_meta; bool special = g_cl_special;
    if (at > 0 && now >= at) g_cl_press_at = 0;
    g_cl_m.unlock();
    if (at == 0 || now < at) return;
    if (!std::filesystem::is_directory(CLIP_DIR)) std::filesystem::create_directory(CLIP_DIR);
    std::vector<std::string> before = clip_files();
    win_key_press(VK_F13, 80);
    g_cl_clips++;
    if (!S("cl_post") || !special) { clip_say("clip saved: " + kind, true); return; }
    clip_say("clip saved: " + kind + ", posting...", true);
    try { clip_upload(kind, meta, before); } catch (...) { clip_say("not posted: exception while uploading", true); }
}

const std::string DUO_URL = "https://odyssey-live.odyssey-live-worker.workers.dev/duo";

mutex g_duo_m;
std::string g_duo_room = "";
std::string g_duo_me = "";
std::vector<std::string> g_duo_mate_key;
std::vector<std::string> g_duo_mate_tok;
std::vector<std::string> g_duo_mate_name;
std::vector<uint64> g_duo_mate_ptr;
std::unordered_map<std::string, int64> g_duo_linked;
std::string g_duo_my_key = "";
std::string g_duo_status = "";
std::string g_duo_toast = "";
int64 g_duo_t = 0;
int64 g_duo_room_t = 0;
int64 g_duo_sent_t = 0;
std::string g_duo_sent_room = "";
bool g_duo_sent_auto = false;

uint64 duo_fnv(const std::string& s, uint64 h) {
    uint64 p = static_cast<uint64>(0x100000001b3);
    for (int64 i = 0; i < s.size(); i++) h = (h ^ (static_cast<uint64>(static_cast<int64>(s[i]) & 0xFF))) * p;
    return h;
}
std::string duo_hash(const std::string& s) {
    uint64 a = duo_fnv("odyssey-duo-a|" + s, (static_cast<uint64>(0xcbf29ce4) << 32) | static_cast<uint64>(0x84222325));
    uint64 b = duo_fnv("odyssey-duo-b|" + s, (static_cast<uint64>(0x6c62272e) << 32) | static_cast<uint64>(0x07bb0142));
    return std::format("{:016x}{:016x}", a, b);
}

bool duo_autopilot_on() { return g_bot_active && g_last_kind >= 40 && g_last_kind <= 45; }
void duo_say(const std::string& s) { g_duo_m.lock(); g_duo_status = s; g_duo_m.unlock(); }

void duo_clear(const std::string& why) {
    g_duo_m.lock();
    g_duo_room = ""; g_duo_me = "";
    g_duo_mate_key.clear(); g_duo_mate_tok.clear(); g_duo_mate_name.clear(); g_duo_mate_ptr.clear();
    g_duo_linked.clear();
    g_duo_status = why;
    g_duo_m.unlock();
    g_duo_ready = false; g_duo_mate_car = 0;
}

void duo_service(int64 now) {
    if (now - g_duo_t < 500) return;
    g_duo_t = now;
    if (!S("duo_on")) { if (g_duo_room.size() > 0) duo_clear(""); else duo_say(""); return; }
    if (!valid_ptr(g_ge) || !valid_ptr(g_car)) { if (g_duo_room.size() > 0) duo_clear("waiting for a match"); else duo_say("waiting for a match"); return; }
    uint64 my_pri = g_g.ru64(g_car + V_PRI);
    int64 my_team = car_team(g_car);
    if (!valid_ptr(my_pri) || my_team < 0) return;
    std::string my_key = uid_key(my_pri + PRI_UNIQUEID);
    if (my_key.size() == 0) return;
    uint64 pa = g_g.ru64(g_ge + GE_PRIS);
    int32 pn = g_g.r32(g_ge + GE_PRIS + 8);
    if (!valid_ptr(pa) || pn < 2 || pn > 16) return;
    std::vector<std::string> keys;
    std::vector<std::string> mk; std::vector<std::string> mn;
    for (int64 i = 0; i < pn; i++) {
        uint64 pri = g_g.ru64(pa + static_cast<uint64>(i) * 8);
        if (!valid_ptr(pri)) continue;
        std::string k = uid_key(pri + PRI_UNIQUEID);
        if (k.size() == 0) continue;
        keys.push_back(k);
        uint64 tm = g_g.ru64(pri + PRI_TEAM);
        int64 t = valid_ptr(tm) ? static_cast<int64>(g_g.r32(tm + TEAM_INDEX)) : -1;
        if (t == my_team && k != my_key) { mk.push_back(k); mn.push_back(read_fstring(pri + PRI_NAME)); }
    }
    if (mk.size() == 0) { if (g_duo_room.size() > 0) duo_clear("no human teammates in this match"); else duo_say("no human teammates in this match"); return; }
    std::sort(keys);
    std::string lobby = "";
    for (int64 i = 0; i < keys.size(); i++) lobby += keys[i] + ",";
    std::string room = duo_hash("room|" + lobby + "|" + std::to_string(my_team));
    std::vector<std::string> mt;
    for (int64 i = 0; i < mk.size(); i++) mt.push_back(duo_hash("me|" + mk[i] + "|" + lobby));
    std::vector<uint64> mp;
    uint64 ca = g_g.ru64(g_ge + GE_CARS);
    int32 cn = g_g.r32(g_ge + GE_CARS + 8);
    for (int64 i = 0; i < mk.size(); i++) {
        uint64 found = 0;
        for (int64 j = 0; j < cn && j < 16; j++) {
            uint64 c = g_g.ru64(ca + static_cast<uint64>(j) * 8);
            if (!valid_ptr(c) || c == g_car) continue;
            uint64 cp = g_g.ru64(c + V_PRI);
            if (valid_ptr(cp) && uid_key(cp + PRI_UNIQUEID) == mk[i]) found = c;
        }
        mp.push_back(found);
    }
    g_duo_m.lock();
    if (room != g_duo_room) { g_duo_linked.clear(); g_duo_room_t = now; }
    g_duo_room = room;
    g_duo_me = duo_hash("me|" + my_key + "|" + lobby);
    g_duo_my_key = my_key;
    g_duo_mate_key = mk; g_duo_mate_tok = mt; g_duo_mate_name = mn; g_duo_mate_ptr = mp;
    bool ready = false; uint64 car = 0; int64 role = 0;
    for (int64 i = 0; i < mk.size(); i++) {
        if (!g_duo_linked.contains(mk[i]) || g_duo_linked[mk[i]] != 1 || !valid_ptr(mp[i])) continue;
        ready = true; car = mp[i]; role = my_key < mk[i] ? 0 : 1;
        break;
    }
    if (g_duo_linked.size() == 0) g_duo_status = now - g_duo_room_t < 60000 ? "looking for Odyssey teammates..." : "no Odyssey teammates in this match";
    g_duo_m.unlock();
    g_duo_ready = ready; g_duo_mate_car = car; g_duo_role = role;
}

void duo_routine(int64 data) {
    sleep_us(250000);
    if (!S("duo_on")) return;
    int64 now = get_tickcount64();
    g_duo_m.lock();
    std::string room = g_duo_room; std::string me = g_duo_me;
    std::vector<std::string> mk = g_duo_mate_key; std::vector<std::string> mt = g_duo_mate_tok; std::vector<std::string> mn = g_duo_mate_name;
    bool linked = g_duo_linked.size() > 0;
    int64 room_t = g_duo_room_t;
    g_duo_m.unlock();
    if (room.size() == 0 || me.size() == 0) return;
    bool auto_on = duo_autopilot_on();
    int64 gap = linked ? 5000 : (now - room_t < 60000 ? 4000 : 20000);
    bool changed = room != g_duo_sent_room || auto_on != g_duo_sent_auto;
    if (!changed && now - g_duo_sent_t < gap) return;
    g_duo_sent_t = now; g_duo_sent_room = room; g_duo_sent_auto = auto_on;
    std::string body = std::format("{{\"room\":\"{}\",\"me\":\"{}\",\"auto\":{}}}", room, me, auto_on ? "true" : "false");
    http_response_t r = http_post(DUO_URL, "application/json", body, 5000);
    if (r.status == 0) { duo_say("duo: can't reach the server (allow network access)"); return; }
    if (!r.ok()) { duo_say(std::format("duo: server said {}", r.status)); return; }
    std::unordered_map<std::string, int64> found;
    std::string newly = "";
    for (int64 i = 0; i < mt.size(); i++) {
        int64 at = r.body.find(mt[i]);
        if (at < 0) continue;
        int64 flag = (at + 33 < r.body.size() && (static_cast<int64>(r.body[at + 33]) & 0xFF) == 49) ? 1 : 0;
        found[mk[i]] = flag;
    }
    g_duo_m.lock();
    if (room == g_duo_room) {
        for (int64 i = 0; i < mk.size(); i++) {
            if (!found.contains(mk[i]) || g_duo_linked.contains(mk[i])) continue;
            if (newly.size() > 0) newly += ", ";
            newly += mn[i];
        }
        g_duo_linked = found;
        if (found.size() > 0) {
            std::string names = "";
            for (int64 i = 0; i < mk.size(); i++) {
                if (!found.contains(mk[i])) continue;
                if (names.size() > 0) names += ", ";
                names += mn[i];
                if (found[mk[i]] == 1) names += " (autopilot)";
            }
            g_duo_status = "linked with " + names;
        }
        if (newly.size() > 0) g_duo_toast = "odyssey duo: linked with " + newly;
    }
    g_duo_m.unlock();
}

const std::string DF_URL = "https://odyssey-live.odyssey-live-worker.workers.dev/lfg/";
const std::string DF_FILE = "duofinder.id";
std::vector<std::string> DF_REGIONS = {"EU", "NA-E", "NA-W", "OCE", "SAM", "ME", "ASIA", "SAF"};
std::vector<std::string> DF_PLS = {"1s", "2s", "3s", "casual", "any"};

struct DfUser { std::string pub; std::string name; std::string rank; std::string region; std::string pl; std::string st; std::string plat; int64 av; };
struct DfSent { std::string pub; std::string state; std::string name; };
struct DfMatch { std::string name; std::string plat; std::string epic; std::string sid; int64 av; std::string pub; };

mutex g_df_m;
std::string g_df_id = "";
std::string g_df_me = "";
std::string g_df_epic = "";
std::string g_df_key = "";
std::string g_df_plat = "";
std::string g_df_sid = "";
std::string g_df_state = "menu";
std::string g_df_rank = "";
std::vector<DfUser> g_df_users;
std::vector<DfUser> g_df_inv;
std::vector<DfSent> g_df_sent;
std::vector<DfMatch> g_df_match;
std::vector<std::string> g_df_actions;
std::unordered_map<std::string, int64> g_df_seen_inv;
std::unordered_map<std::string, int64> g_df_seen_match;
std::string g_df_status = "";
std::string g_df_toast = "";
bool g_df_online = false;
bool g_df_refresh = false;
std::string g_df_shown = "";
int64 g_df_sent_t = 0;
int64 g_df_ui_t = 0;
int64 g_df_collect_t = 0;
int64 g_df_av_me = 0;
std::unordered_map<int64, int64> g_df_av_state;
std::unordered_map<int64, std::vector<uint8>> g_df_av_bytes;
std::unordered_map<int64, int64> g_df_av_bmp;

std::vector<std::string> df_split(const std::string& s, int64 sep) {
    std::vector<std::string> out;
    std::string cur = "";
    for (int64 i = 0; i < s.size(); i++) {
        int64 ch = static_cast<int64>(s[i]) & 0xFF;
        if (ch == sep) { out.push_back(cur); cur = ""; }
        else if (ch != 13) cur += s.substr(i, 1);
    }
    out.push_back(cur);
    return out;
}
std::string df_safe(const std::string& s, int64 max) {
    std::string o = "";
    for (int64 i = 0; i < s.size() && o.size() < max; i++) {
        int64 ch = static_cast<int64>(s[i]) & 0xFF;
        if (ch >= 32 && ch < 127 && ch != 34 && ch != 92 && ch != 124) o += chr(ch);
    }
    return o;
}
std::string df_name_ok(const std::string& s) {
    std::string o = "";
    for (int64 i = 0; i < s.size() && o.size() < 24; i++) {
        int64 ch = static_cast<int64>(s[i]) & 0xFF;
        bool ok = (ch >= 48 && ch <= 57) || (ch >= 65 && ch <= 90) || (ch >= 97 && ch <= 122) || ch == 95 || ch == 46 || ch == 45 || ch == 32;
        if (ok) o += chr(ch);
    }
    return o;
}

void df_save_file() {
    file_write(DF_FILE, g_df_id + "\n" + g_df_epic + "\n" + g_df_key + "\n" + g_df_plat + "\n" + g_df_sid + "\n");
}
void df_load_file() {
    if (g_df_id.size() == 32) return;
    std::string s = file_read(DF_FILE);
    std::vector<std::string> ls = df_split(s, 10);
    if (ls.size() > 0 && ls[0].size() == 32) {
        g_df_id = ls[0];
        if (ls.size() > 1) g_df_epic = df_safe(ls[1], 32);
        if (ls.size() > 2) g_df_key = ls[2];
        if (ls.size() > 3) g_df_plat = df_safe(ls[3], 8);
        if (ls.size() > 4) g_df_sid = df_safe(ls[4], 20);
        return;
    }
    g_df_id = duo_hash(std::format("df|{}|{}|{}|{}", rdtsc(), get_tickcount64(), perf_time(), get_username()));
    df_save_file();
}

int64 df_int(const std::string& s) {
    int64 v = 0;
    for (int64 i = 0; i < s.size() && i < 12; i++) {
        int64 ch = static_cast<int64>(s[i]) & 0xFF;
        if (ch < 48 || ch > 57) return 0;
        v = v * 10 + (ch - 48);
    }
    return v;
}
int64 df_av_bitmap(int64 id) {
    if (id <= 0) return 0;
    int64 h = 0;
    g_df_m.lock();
    if (!g_df_av_state.contains(id)) { if (g_df_av_state.size() < 96) g_df_av_state[id] = 1; }
    else if (g_df_av_state[id] == 4) h = g_df_av_bmp[id];
    else if (g_df_av_state[id] == 2) {
        int64 b = create_bitmap(g_df_av_bytes[id]);
        g_df_av_bytes.erase(id);
        if (b != 0) { g_df_av_bmp[id] = b; g_df_av_state[id] = 4; h = b; } else g_df_av_state[id] = 3;
    }
    g_df_m.unlock();
    return h;
}
void df_av_tick() {
    int64 want = 0;
    g_df_m.lock();
    for (auto& kv : g_df_av_state) { if (kv.second == 1) { want = kv.first; break; } }
    g_df_m.unlock();
    if (want == 0) return;
    http_response_t r = http_get(std::format("https://perception.cx/data/avatars/m/{}/{}.jpg", want / 1000, want), 6000);
    std::vector<uint8> bytes;
    if (r.status == 200) for (int64 i = 0; i < r.body.size(); i++) bytes.push_back(static_cast<uint8>(static_cast<int64>(r.body[i]) & 0xFF));
    g_df_m.lock();
    if (bytes.size() > 64) { g_df_av_bytes[want] = bytes; g_df_av_state[want] = 2; } else g_df_av_state[want] = 3;
    g_df_m.unlock();
}

int64 df_playlist_id() {
    int64 p = static_cast<int64>(gv("df_pl"));
    if (p == 0) return 10;
    if (p == 2) return 13;
    return 11;
}

void df_collect(int64 now) {
    if (now - g_df_collect_t < 1000) return;
    g_df_collect_t = now;
    if (!S("df_on")) return;
    std::string st = "menu";
    if (valid_ptr(g_ge) && valid_ptr(g_car)) {
        uint64 c = g_g.ru64(g_car + O_CLASS);
        st = name_of(g_g.ru64(g_base + RVA_GNAMES), g_g.r32(c + O_NAME)) == "Car_Freeplay_TA" ? "freeplay" : "match";
        uint64 pri = g_g.ru64(g_car + V_PRI);
        if (valid_ptr(pri)) {
            uint64 uid = g_g.ru64(pri + PRI_UNIQUEID);
            std::string plat = "epic"; std::string sid = "";
            if ((uid >> 32) == static_cast<uint64>(0x01100001)) { plat = "steam"; sid = std::format("{}", uid); }
            else if (uid != 0) plat = "console";
            std::string epic = plat == "epic" ? df_safe(read_fstring(pri + PRI_NAME), 32) : "";
            std::string key = uid_key(pri + PRI_UNIQUEID);
            if (key.size() > 0 && (epic != g_df_epic || key != g_df_key || plat != g_df_plat || sid != g_df_sid)) {
                g_df_m.lock(); g_df_epic = epic; g_df_key = key; g_df_plat = plat; g_df_sid = sid; g_df_m.unlock();
                g_df_refresh = true;
                if (g_df_id.size() == 32) df_save_file();
            }
        }
    }
    std::string rank = "";
    if (g_df_key.size() > 0) {
        MmrEntry me;
        if (mmr_lookup(g_df_key, df_playlist_id(), me)) rank = me.tier <= 0 ? "unranked" : rank_short(me.tier, me.div);
    }
    g_df_m.lock(); g_df_state = st; if (rank.size() > 0) g_df_rank = rank; g_df_m.unlock();
}

int64 df_add_mode(DfMatch& m) {
    if (m.plat == "epic" && m.epic.size() > 0) return 0;
    if (m.plat == "steam" && g_df_plat == "steam" && m.sid.size() > 0) return 1;
    if (g_df_plat == "epic" && g_df_epic.size() > 0) return 2;
    return 3;
}
std::string df_how(DfMatch& m) {
    int64 k = df_add_mode(m);
    if (k == 0) return "add epic name " + m.epic;
    if (k == 1) return "add them on steam (copy link in the duo finder)";
    if (k == 2) return "they got your epic name and add you";
    return "no shared platform: one of you needs an epic account linked in rocket league";
}

void df_say(const std::string& s) { g_df_m.lock(); g_df_status = s; g_df_m.unlock(); }

void df_parse(const std::string& body) {
    std::vector<DfUser> us; std::vector<DfUser> inv; std::vector<DfSent> sent; std::vector<DfMatch> ms;
    std::string me = "";
    std::vector<std::string> ls = df_split(body, 10);
    for (int64 i = 0; i < ls.size(); i++) {
        std::string l = ls[i];
        if (l.size() < 3) continue;
        std::string tag = l.substr(0, 2);
        std::vector<std::string> f = df_split(l.substr(2, l.size() - 2), 124);
        if (tag == "ME") { me = l.substr(3, l.size() - 3); continue; }
        if (tag == "A ") { g_df_av_me = df_int(l.substr(2, l.size() - 2)); continue; }
        if (tag == "U " && f.size() >= 6) {
            DfUser u; u.pub = f[0]; u.name = f[1]; u.rank = f[2]; u.region = f[3]; u.pl = f[4]; u.st = f[5]; u.plat = "epic"; if (f.size() >= 7) u.plat = f[6]; u.av = 0; if (f.size() >= 8) u.av = df_int(f[7]);
            us.push_back(u);
        } else if (tag == "I " && f.size() >= 5) {
            DfUser u; u.pub = f[0]; u.name = f[1]; u.rank = f[2]; u.region = f[3]; u.pl = f[4]; u.st = ""; u.plat = "epic"; if (f.size() >= 6) u.plat = f[5]; u.av = 0; if (f.size() >= 7) u.av = df_int(f[6]);
            inv.push_back(u);
        } else if (tag == "S " && f.size() >= 3) {
            DfSent s; s.pub = f[0]; s.state = f[1]; s.name = f[2]; sent.push_back(s);
        } else if (tag == "M " && f.size() >= 4) {
            DfMatch m; m.name = f[0]; m.plat = f[1]; m.epic = f[2]; m.sid = f[3]; m.av = 0; if (f.size() >= 5) m.av = df_int(f[4]); m.pub = ""; if (f.size() >= 6) m.pub = f[5]; ms.push_back(m);
        }
    }
    std::string note = "";
    int64 now = get_tickcount64();
    for (int64 i = 0; i < inv.size(); i++) {
        if (g_df_seen_inv.contains(inv[i].pub) && now - g_df_seen_inv[inv[i].pub] < 120000) continue;
        g_df_seen_inv[inv[i].pub] = now;
        note = std::format("duo finder: {} ({} {} {}) wants to duo, open the duo finder (people tab on the menu edge)", inv[i].name, inv[i].rank, inv[i].region, inv[i].pl);
    }
    for (int64 i = 0; i < ms.size(); i++) {
        std::string k = ms[i].name + "|" + ms[i].plat + "|" + ms[i].epic + "|" + ms[i].sid;
        if (g_df_seen_match.contains(k)) continue;
        g_df_seen_match[k] = now;
        note = std::format("duo finder: you and {} are a duo, {}", ms[i].name, df_how(ms[i]));
    }
    g_df_m.lock();
    g_df_me = me; g_df_users = us; g_df_inv = inv; g_df_sent = sent; g_df_match = ms;
    if (note.size() > 0 && S("df_toast")) g_df_toast = note;
    g_df_m.unlock();
}

bool df_post(const std::string& path, const std::string& extra, std::string& out) {
    std::string body = "{\"id\":\"" + g_df_id + "\"" + extra + "}";
    http_response_t r = http_post(DF_URL + path, "application/json", body, 5000);
    out = r.body;
    if (r.status == 0) { df_say("can't reach the Odyssey server (allow network access)"); return false; }
    if (r.status != 200) { df_say(std::format("{}: {}", path, df_safe(r.body, 60))); return false; }
    return true;
}

void df_routine(int64 data) {
    sleep_ms(250);
    int64 now = get_tickcount64();
    if (!S("df_on")) {
        if (g_df_online) {
            std::string o = "";
            df_post("leave", "", o);
            g_df_online = false;
            g_df_m.lock(); g_df_users.clear(); g_df_inv.clear(); g_df_sent.clear(); g_df_actions.clear(); g_df_m.unlock();
        }
        df_say("");
        std::string nm = S("df_name") ? df_name_ok(get_username()) : "";
        g_df_m.lock(); g_df_shown = nm; g_df_m.unlock();
        sleep_ms(500);
        return;
    }
    df_load_file();
    std::string user = get_username();
    if (user.size() == 0) { df_say("waiting for Perception login"); return; }
    g_df_m.lock();
    std::vector<std::string> acts = g_df_actions;
    g_df_actions.clear();
    g_df_m.unlock();
    bool acted = false;
    if (g_df_online) {
        for (int64 i = 0; i < acts.size() && i < 5; i++) {
            std::vector<std::string> a = df_split(acts[i], 124);
            std::string o = "";
            if (a[0] == "invite" && a.size() >= 2) { if (df_post("invite", ",\"to\":\"" + a[1] + "\"", o)) df_say("invite sent"); }
            else if (a[0] == "respond" && a.size() >= 3) { if (df_post("respond", ",\"from\":\"" + a[1] + "\",\"accept\":" + (a[2] == "1" ? "true" : "false"), o)) df_say(a[2] == "1" ? "accepted" : "declined"); }
            else if (a[0] == "unblock") { if (df_post("unblock", "", o)) df_say("blocked list cleared"); }
            else if (a[0] == "block" && a.size() >= 2) { if (df_post("block", ",\"who\":\"" + a[1] + "\"", o)) df_say("blocked, you won't see each other again"); }
            acted = true;
        }
    }
    if (acted) g_df_refresh = true;
    bool watching = now - g_df_ui_t < 2000;
    if (watching) df_av_tick();
    int64 every = watching ? 2500 : 10000;
    bool due = !g_df_online || g_df_refresh || now - g_df_sent_t >= every;
    if (!due || now - g_df_sent_t < 2100) return;
    g_df_refresh = false;
    g_df_m.lock();
    std::string epic = g_df_epic; std::string st = g_df_state; std::string rank = "?"; if (g_df_rank.size() > 0) rank = g_df_rank;
    g_df_m.unlock();
    std::string shown = S("df_name") ? df_name_ok(user) : "";
    if (shown.size() == 0) shown = "odyssey-" + g_df_id.substr(0, 4);
    g_df_m.lock(); g_df_shown = shown; g_df_m.unlock();
    int64 ri = static_cast<int64>(gv("df_region")); if (ri < 0 || ri >= DF_REGIONS.size()) ri = 0;
    int64 pi = static_cast<int64>(gv("df_pl")); if (pi < 0 || pi >= DF_PLS.size()) pi = 1;
    std::string plat = g_df_plat.size() > 0 ? g_df_plat : "epic";
    std::string extra = std::format(",\"name\":\"{}\",\"rank\":\"{}\",\"region\":\"{}\",\"pl\":\"{}\",\"st\":\"{}\",\"epic\":\"{}\"",
        shown, df_safe(rank, 8), DF_REGIONS[ri], DF_PLS[pi], st, epic);
    extra = extra + std::format(",\"plat\":\"{}\",\"sid\":\"{}\",\"look\":true", plat, g_df_sid);
    std::string out = "";
    g_df_sent_t = now;
    if (!df_post("presence", extra, out)) { g_df_online = false; return; }
    if (!g_df_online) df_say(g_df_plat.size() > 0 ? "online, others can see you and invite you" : "online. Join free play once so Odyssey learns your account for invites");
    g_df_online = true;
    df_parse(out);
}

void df_queue(const std::string& a) {
    g_df_m.lock();
    if (g_df_actions.size() < 8) g_df_actions.push_back(a);
    g_df_m.unlock();
}

const int64 HM_VK_1 = 0x31;

mutex g_hm_m;
int64 g_hm_t = 0;
std::string g_hm_status = "";
bool g_hm_want_cam = true;
int64 g_hm_want_since = 0;
int64 g_hm_react_ms = 300;
int64 g_hm_last_toggle = -100000;
bool g_hm_we_off = false;
int64 g_hm_carry_since = 0;
int64 g_hm_cam_toggles = 0;
uint64 g_hm_ge = 0;
int64 g_hm_s0 = -1; int64 g_hm_s1 = -1;
int64 g_hm_win = -1;
std::vector<uint64> g_hm_pris;
std::vector<int64> g_hm_goals; std::vector<int64> g_hm_assists; std::vector<int64> g_hm_saves;
int64 g_hm_chat_at = 0;
int64 g_hm_chat_group = 0; int64 g_hm_chat_slot = 0;
std::string g_hm_chat_text = "";
int64 g_hm_last_chat = -100000;
int64 g_hm_chats = 0;

bool hm_autopilot() { return g_bot_active && g_last_kind >= 40 && g_last_kind <= 45; }
int64 g_hm_auto_t = -100000;
uint64 g_hm_pri = 0;
int64 g_hm_team = 0;

std::vector<float64> hm_ball() {
    std::vector<float64> o;
    if (!valid_ptr(g_ge)) return o;
    uint64 ba = g_g.ru64(g_ge + GE_BALLS);
    if (!valid_ptr(ba) || g_g.r32(g_ge + GE_BALLS + 8) <= 0) return o;
    uint64 b = g_g.ru64(ba);
    if (!valid_ptr(b)) return o;
    float64 vx = g_g.rf32(b + RB_STATE + 0x1C); float64 vy = g_g.rf32(b + RB_STATE + 0x20); float64 vz = g_g.rf32(b + RB_STATE + 0x24);
    o.push_back(g_g.rf32(b + RB_STATE + 0x10)); o.push_back(g_g.rf32(b + RB_STATE + 0x14)); o.push_back(g_g.rf32(b + RB_STATE + 0x18));
    o.push_back(sqrt(vx * vx + vy * vy + vz * vz));
    return o;
}

bool hm_kickoff() {
    std::vector<float64> b = hm_ball();
    if (b.size() != 4) return false;
    return abs(b[0]) < 50.0 && abs(b[1]) < 50.0 && b[3] < 10.0;
}

void hm_queue_chat(int64 now, int64 group, int64 slot, const std::string& text, float64 chance_pct, int64 dmin, int64 dmax) {
    if (ce_rand() * 100.0 >= chance_pct) return;
    if (now - g_hm_last_chat < 12000) return;
    g_hm_m.lock();
    if (g_hm_chat_at == 0) {
        g_hm_chat_at = now + dmin + static_cast<int64>(ce_rand() * static_cast<float64>(dmax - dmin));
        g_hm_chat_group = group; g_hm_chat_slot = slot; g_hm_chat_text = text;
    }
    g_hm_m.unlock();
}

uint64 hm_cam_actor() {
    if (!valid_ptr(g_cam)) return 0;
    uint64 cs = g_g.ru64(g_cam + HM_CAM_CSA);
    return valid_ptr(cs) ? cs : 0;
}

void hm_cam_set(uint64 cs, bool on) {
    uint32 f = g_g.ru32(cs + HM_CSA_FLAGS);
    uint32 nf = on ? (f | 1u) : (f & 0xFFFFFFFEu);
    wsu32(cs + HM_CSA_FLAGS, nf | 8u);
}

void hm_cam_service(int64 now) {
    if (!S("hm_cam")) return;
    uint64 cs = hm_cam_actor();
    if (cs == 0) return;
    bool cam_on = (g_g.ru32(cs + HM_CSA_FLAGS) & 1u) != 0;
    if (!(ge_state() == "Active") || hm_kickoff()) { g_hm_want_since = 0; g_hm_carry_since = 0; return; }

    std::vector<float64> bl = hm_ball();
    if (bl.size() != 4) return;
    float64 bx = bl[0]; float64 by = bl[1]; float64 bz = bl[2];
    float64 cx = g_g.rf32(g_car + RB_STATE + 0x10); float64 cy = g_g.rf32(g_car + RB_STATE + 0x14); float64 cz = g_g.rf32(g_car + RB_STATE + 0x18);
    bool wheels = (g_g.ru32(g_car + V_FLAGS) & 0x10u) != 0;
    float64 dx = bx - cx; float64 dy = by - cy; float64 dz = bz - cz;
    float64 flat = sqrt(dx * dx + dy * dy);
    bool roof_carry = wheels && cz < 120.0 && flat < 170.0 && dz > 90.0 && dz < 200.0;
    bool wall_carry = wheels && cz > 350.0 && sqrt(flat * flat + dz * dz) < 330.0;
    if (roof_carry || wall_carry) { if (g_hm_carry_since == 0) g_hm_carry_since = now; }
    else g_hm_carry_since = 0;
    bool want = !(g_hm_carry_since > 0 && now - g_hm_carry_since > 450);
    if (!want && !cam_on && !g_hm_we_off) return;

    if (want != g_hm_want_cam || g_hm_want_since == 0) {
        g_hm_want_cam = want; g_hm_want_since = now;
        g_hm_react_ms = 220 + static_cast<int64>(ce_rand() * 260.0);
    }
    if (cam_on == want) return;
    if (want && !g_hm_we_off) return;
    if (now - g_hm_want_since < g_hm_react_ms) return;
    if (now - g_hm_last_toggle < 1500) return;
    g_hm_last_toggle = now;
    hm_cam_set(cs, want);
    g_hm_we_off = !want;
    g_hm_cam_toggles++;
}

void hm_cam_release() {
    if (!g_hm_we_off) return;
    g_hm_we_off = false;
    uint64 cs = hm_cam_actor();
    if (cs != 0) hm_cam_set(cs, true);
}

void hm_chat_service(int64 now) {
    if (!S("hm_chat") || now - g_hm_auto_t > 20000) { g_hm_ge = 0; g_hm_win = -1; return; }
    float64 pct = gv("hm_chat_pct");
    uint64 ti = ds_table("TeamInfo");
    uint64 ge = ds_table("GameEvent");
    if (ti == 0 || ge == 0) return;
    int64 win = ds_int(ge, 0, "WinningTeam");
    if (S("hm_gg") && g_hm_win < 0 && win >= 0) {
        g_hm_last_chat = -100000;
        g_hm_chat_at = 0;
        hm_queue_chat(now, 1, 1, "gg", 85.0, 1500, 4000);
    }
    g_hm_win = win;
    if (!valid_ptr(g_ge) || !valid_ptr(g_hm_pri) || now - g_hm_auto_t > 10000) return;
    int64 s0 = ds_int(ti, 0, "Score"); int64 s1 = ds_int(ti, 1, "Score");
    uint64 pri = g_hm_pri;
    int64 team = g_hm_team;

    std::vector<uint64> pris; std::vector<int64> goals; std::vector<int64> assists; std::vector<int64> saves; std::vector<int64> teams;
    uint64 pa = g_g.ru64(g_ge + GE_PRIS);
    int32 pn = g_g.r32(g_ge + GE_PRIS + 8);
    for (int64 i = 0; i < pn && i < 16; i++) {
        uint64 p = g_g.ru64(pa + static_cast<uint64>(i) * 8);
        if (!valid_ptr(p)) continue;
        uint64 tm = g_g.ru64(p + PRI_TEAM);
        if (!valid_ptr(tm)) continue;
        pris.push_back(p); teams.push_back(static_cast<int64>(g_g.r32(tm + TEAM_INDEX)));
        goals.push_back(static_cast<int64>(g_g.r32(p + HM_GOALS)));
        assists.push_back(static_cast<int64>(g_g.r32(p + HM_ASSISTS)));
        saves.push_back(static_cast<int64>(g_g.r32(p + HM_SAVES)));
    }
    bool same = g_hm_ge == g_ge && g_hm_pris.size() == pris.size();
    for (int64 i = 0; same && i < pris.size(); i++) if (pris[i] != g_hm_pris[i]) same = false;
    if (!same) {
        g_hm_ge = g_ge; g_hm_pris = pris; g_hm_goals = goals; g_hm_assists = assists; g_hm_saves = saves;
        g_hm_s0 = s0; g_hm_s1 = s1;
        return;
    }

    bool scored0 = s0 == g_hm_s0 + 1; bool scored1 = s1 == g_hm_s1 + 1;
    if (scored0 || scored1) {
        int64 st = scored1 ? 1 : 0;
        bool mine = st == team;
        bool i_scored = false; bool mate_assist = false;
        for (int64 i = 0; i < pris.size(); i++) {
            if (pris[i] == pri && goals[i] > g_hm_goals[i]) i_scored = true;
            if (pris[i] != pri && teams[i] == team && assists[i] > g_hm_assists[i]) mate_assist = true;
        }
        if (mine && i_scored && mate_assist) hm_queue_chat(now, 2, 3, "Thanks!", pct * 1.4, 900, 2200);
        else if (mine && !i_scored) hm_queue_chat(now, 2, 1, "Nice shot!", pct, 800, 2000);
        else if (!mine) hm_queue_chat(now, 2, 1, "Nice shot!", pct * 0.5, 1100, 2400);
    } else {
        for (int64 i = 0; i < pris.size(); i++) {
            if (pris[i] == pri || saves[i] <= g_hm_saves[i]) continue;
            if (teams[i] == team) hm_queue_chat(now, 2, 4, "What a save!", pct, 700, 1800);
            else hm_queue_chat(now, 2, 4, "What a save!", pct * 0.35, 900, 2000);
        }
    }
    g_hm_goals = goals; g_hm_assists = assists; g_hm_saves = saves; g_hm_s0 = s0; g_hm_s1 = s1;
}

void hm_service(int64 now) {
    if (now - g_hm_t < 50) return;
    g_hm_t = now;
    if (!S("hm_on")) { hm_cam_release(); g_hm_ge = 0; g_hm_win = -1; g_hm_auto_t = -100000; g_hm_want_since = 0; return; }
    bool driving = hm_autopilot() && valid_ptr(g_car) && valid_ptr(g_ge);
    if (driving) {
        uint64 pri = g_g.ru64(g_car + V_PRI);
        if (valid_ptr(pri)) { g_hm_auto_t = now; g_hm_pri = pri; g_hm_team = car_team(g_car); }
        hm_cam_service(now);
    } else { hm_cam_release(); g_hm_want_since = 0; g_hm_carry_since = 0; }
    hm_chat_service(now);
}

void hm_routine(int64 data) {
    sleep_us(40000);
    if (!S("hm_on")) return;
    int64 now = get_tickcount64();
    g_hm_m.lock();
    int64 at = g_hm_chat_at; int64 grp = g_hm_chat_group; int64 slot = g_hm_chat_slot; std::string text = g_hm_chat_text;
    bool send = at > 0 && now >= at;
    if (send) g_hm_chat_at = 0;
    g_hm_m.unlock();

    if (!send) return;
    if (now - at > 3000 || now - g_hm_auto_t > 20000) return;
    if (!(text == "gg") && hm_kickoff()) return;
    win_key_press(HM_VK_1 + grp - 1, 50 + static_cast<int64>(ce_rand() * 40.0));
    sleep_us(130000 + static_cast<int64>(ce_rand() * 150000.0));
    if (!(text == "gg") && hm_kickoff()) return;
    win_key_press(HM_VK_1 + slot - 1, 50 + static_cast<int64>(ce_rand() * 40.0));
    g_hm_last_chat = get_tickcount64();
    g_hm_chats++;
    g_hm_status = "last chat: " + text;
}

int64 g_f_tiny = 0; int64 g_f_label = 0; int64 g_f_big = 0;
int64 g_f_semi = 0; int64 g_f_cap = 0; int64 g_f_head = 0; int64 g_f_body = 0; int64 g_f_small = 0;

color C(float64 r, float64 g, float64 b, float64 a) {
    return color(static_cast<uint8>(clamp(r, 0.0, 1.0) * 255.0), static_cast<uint8>(clamp(g, 0.0, 1.0) * 255.0),
                 static_cast<uint8>(clamp(b, 0.0, 1.0) * 255.0), static_cast<uint8>(clamp(a, 0.0, 1.0) * 255.0));
}
color wa(color c, float64 a) { return color(c.r, c.g, c.b, static_cast<uint8>(clamp(a, 0.0, 1.0) * 255.0)); }
color wmul(color c, float64 a) { return color(c.r, c.g, c.b, static_cast<uint8>(clamp(static_cast<float64>(c.a) * a, 0.0, 255.0))); }
float64 g_us = 1.0;
float64 g_us_fonts = 0.0;
bool g_ui_xf = false;
float64 g_sw_real = 1920.0; float64 g_sh_real = 1080.0;
float64 uk() { if (g_ui_xf) return g_us; return 1.0; }
float64 PX(float64 v) { if (g_ui_xf) return floor(v * g_us + 0.5); return v; }
float64 PS(float64 v) { if (g_ui_xf) return v * g_us; return v; }
void ui_begin() { if (g_ui_xf) return; g_ui_xf = true; g_sw_real = SW; g_sh_real = SH; SW = SW / g_us; SH = SH / g_us; }
void ui_end() { if (!g_ui_xf) return; g_ui_xf = false; SW = g_sw_real; SH = g_sh_real; }

void ln(float64 x1, float64 y1, float64 x2, float64 y2, color c, float64 th) { draw_line(vec2(PS(x1), PS(y1)), vec2(PS(x2), PS(y2)), c, th * uk()); }
void fcirc(float64 x, float64 y, float64 r, color c) { draw_circle(vec2(PS(x), PS(y)), PS(r), c, 1.0, true); }
void circ(float64 x, float64 y, float64 r, color c, float64 th) { draw_circle(vec2(PS(x), PS(y)), PS(r), c, th * uk(), false); }
void ftri(float64 x1, float64 y1, float64 x2, float64 y2, float64 x3, float64 y3, color c) {
    draw_triangle(vec2(PS(x1), PS(y1)), vec2(PS(x2), PS(y2)), vec2(PS(x3), PS(y3)), c, 1.0, true);
}
void txt(const std::string& s, float64 x, float64 y, color c, int64 f) { draw_text(s, vec2(PX(x), PX(y)), c, f, 0, color(0, 0, 0, 0), 0.0); }
void txts(const std::string& s, float64 x, float64 y, color c, int64 f) {
    draw_text(s, vec2(PX(x) + 1.0, PX(y) + 1.0), color(0, 0, 0, static_cast<uint8>(static_cast<float64>(c.a) * 0.85)), f, 0, color(0, 0, 0, 0), 0.0);
    draw_text(s, vec2(PX(x), PX(y)), c, f, 0, color(0, 0, 0, 0), 0.0);
}
float64 txw(const std::string& s, int64 f) { vec2 v = get_text_size(f, s); return v.x / uk(); }
void txtc(const std::string& s, float64 cx, float64 y, color c, int64 f) { txts(s, cx - txw(s, f) * 0.5, y, c, f); }
int64 imax(int64 a, int64 b) { if (a > b) return a; return b; }
int64 imin(int64 a, int64 b) { if (a < b) return a; return b; }

void line3(float64 x1, float64 y1, float64 z1, float64 x2, float64 y2, float64 z2, color c, float64 th) {
    float64 ax = 0.0; float64 ay = 0.0; float64 bx = 0.0; float64 by = 0.0;
    if (proj(x1, y1, z1, ax, ay) && proj(x2, y2, z2, bx, by)) ln(ax, ay, bx, by, c, th);
}
void ring3(float64 x, float64 y, float64 z, float64 nx, float64 ny, float64 nz, float64 r, color c, float64 th, int64 seg) {
    float64 ax = 1.0; float64 ay = 0.0; float64 az = 0.0;
    if (abs(nx) > 0.9) { ax = 0.0; ay = 1.0; }
    float64 d = ax * nx + ay * ny + az * nz;
    float64 ux = ax - nx * d; float64 uy = ay - ny * d; float64 uz = az - nz * d;
    float64 ul = sqrt(ux * ux + uy * uy + uz * uz);
    ux = ux / ul; uy = uy / ul; uz = uz / ul;
    float64 vx = ny * uz - nz * uy; float64 vy = nz * ux - nx * uz; float64 vz = nx * uy - ny * ux;
    float64 px = 0.0; float64 py = 0.0; bool pok = false;
    for (int64 i = 0; i <= seg; i++) {
        float64 a = 6.283185307179586 * static_cast<float64>(i) / static_cast<float64>(seg);
        float64 ca = cos(a) * r; float64 sa = sin(a) * r;
        float64 sx = 0.0; float64 sy = 0.0;
        bool ok = proj(x + ux * ca + vx * sa, y + uy * ca + vy * sa, z + uz * ca + vz * sa, sx, sy);
        if (ok && pok) ln(px, py, sx, sy, c, th);
        px = sx; py = sy; pok = ok;
    }
}

color acc_c() { color c = gcol("ui_acc"); return color(c.r, c.g, c.b, 255); }
color acc_c2() {
    color c = acc_c();
    return color(static_cast<uint8>(static_cast<float64>(c.r) + (255.0 - static_cast<float64>(c.r)) * 0.35),
                 static_cast<uint8>(static_cast<float64>(c.g) + (255.0 - static_cast<float64>(c.g)) * 0.35),
                 static_cast<uint8>(static_cast<float64>(c.b) + (255.0 - static_cast<float64>(c.b)) * 0.35), 255);
}
#define M_BG      color(10, 10, 13, 250)
#define M_RAIL    color(13, 13, 17, 255)
#define M_CARD    color(15, 15, 19, 255)
#define M_FIELD   color(23, 23, 29, 255)
#define M_FIELD2  color(31, 31, 39, 255)
#define M_BORDER  color(52, 52, 62, 255)
#define M_LINE    color(34, 34, 42, 255)
#define M_TEXT    color(236, 236, 242, 255)
#define M_SUB     color(190, 190, 202, 255)
#define M_MUTED   color(142, 142, 156, 255)
#define M_DIM     color(96, 96, 110, 255)
#define M_ACC     acc_c()
#define M_ACC2    acc_c2()
#define M_OK      color(110, 220, 150, 255)
#define M_WARN    color(240, 170, 80, 255)

const float64 WIN_W = 780.0;
const float64 WIN_H = 540.0;
const float64 RAIL_W = 54.0;
const float64 HEAD_H = 40.0;
const float64 FOOT_H = 24.0;
const float64 ROW_H = 22.0;

int64 g_f_mono = 0;
int64 g_f_mono_s = 0;

bool g_menu = false;
float64 g_open = 0.0;
bool g_panic = false;
vec2 g_mp;
bool g_click = false;
bool g_rclick = false;
bool g_down = false;
float64 g_wheel = 0.0;
int64 g_active = 0;
std::string g_bind = "";
std::string g_pick = "";
float64 g_pick_x = 0.0; float64 g_pick_y = 0.0;
float64 g_pk_h = 0.0; float64 g_pk_s = 1.0; float64 g_pk_v = 1.0;
bool g_drag_win = false;
float64 g_drag_dx = 0.0; float64 g_drag_dy = 0.0;
float64 g_ui_a = 1.0;
int64 g_last_ms = 0;
float64 g_dt = 0.016;
float64 g_time = 0.0;
float64 g_draw_ms = 0.0;

bool g_vp_on = false;
float64 g_vp_x = 0.0; float64 g_vp_y = 0.0; float64 g_vp_w = 0.0; float64 g_vp_h = 0.0;
std::vector<float64> g_col_x = {0.0, 0.0};
std::vector<float64> g_col_y = {0.0, 0.0};
float64 g_col_w = 0.0;
std::unordered_map<int64, float64> g_card_h;
int64 g_card_i = 0;
int64 g_card_col = 0;
float64 g_card_x = 0.0; float64 g_card_y = 0.0; float64 g_card_w = 0.0;
float64 g_cx = 0.0; float64 g_cy = 0.0; float64 g_cw = 0.0;
std::vector<float64> g_ind_y;
float64 g_scroll = 0.0;
float64 g_scroll_a = 0.0;
int64 g_page_prev = -1;
float64 g_page_t = 1.0;
std::unordered_map<int64, float64> g_anim;
std::unordered_map<std::string, float64> g_sub;

std::string g_tip = "";
std::string g_tip_key = "";
float64 g_tip_t = 0.0;
float64 g_tip_x = 0.0; float64 g_tip_y = 0.0;
bool g_tip_seen = false;

std::vector<std::string> g_toast_msg;
std::vector<int64> g_toast_t;
void toast(const std::string& m) {
    g_toast_msg.push_back(m);
    g_toast_t.push_back(get_tickcount64());
    if (g_toast_msg.size() > 5) {
        std::vector<std::string> a; std::vector<int64> b;
        for (int64 i = 1; i < g_toast_msg.size(); i++) { a.push_back(g_toast_msg[i]); b.push_back(g_toast_t[i]); }
        g_toast_msg = a; g_toast_t = b;
    }
}

float64 anim_to(int64 id, float64 target, float64 speed) {
    if (!g_anim.contains(id)) g_anim[id] = target;
    float64 v = g_anim[id];
    v = v + (target - v) * (1.0 - exp(-speed * g_dt));
    if (abs(target - v) < 0.001) v = target;
    g_anim[id] = v;
    return v;
}
int64 sid(const std::string& s) {
    int64 h = 1469598103;
    for (int64 i = 0; i < s.size(); i++) h = (h * 31 + ord(s[i])) % 1000000007;
    return 10000000 + h;
}
color ua(color c) { return color(c.r, c.g, c.b, static_cast<uint8>(static_cast<float64>(c.a) * g_ui_a)); }
color uaa(color c, float64 a) { return color(c.r, c.g, c.b, static_cast<uint8>(clamp(static_cast<float64>(c.a) * a * g_ui_a, 0.0, 255.0))); }
color mix(color a, color b, float64 t) {
    float64 u = clamp(t, 0.0, 1.0);
    return color(static_cast<uint8>(a.r + (b.r - a.r) * u), static_cast<uint8>(a.g + (b.g - a.g) * u),
                 static_cast<uint8>(a.b + (b.b - a.b) * u), static_cast<uint8>(a.a + (b.a - a.a) * u));
}
vec2 px_size(float64 x, float64 y, float64 w, float64 h) {
    float64 x0 = PX(x); float64 y0 = PX(y);
    float64 ww = PX(x + w) - x0; float64 hh = PX(y + h) - y0;
    if (w > 0.0 && ww < 1.0) ww = 1.0;
    if (h > 0.0 && hh < 1.0) hh = 1.0;
    return vec2(ww, hh);
}
void rr(float64 x, float64 y, float64 w, float64 h, color c, float64 r) { draw_rect_filled(vec2(PX(x), PX(y)), px_size(x, y, w, h), ua(c), PS(r), 0); }
void rro(float64 x, float64 y, float64 w, float64 h, color c, float64 r) { draw_rect(vec2(PX(x), PX(y)), px_size(x, y, w, h), ua(c), 1.0, PS(r), 0); }
void rrt(float64 x, float64 y, float64 w, float64 h, color c, float64 th, float64 r) { draw_rect(vec2(PS(x), PS(y)), vec2(PS(w), PS(h)), c, th * uk(), PS(r), 0); }
void grad(float64 x, float64 y, float64 w, float64 h, std::vector<color>& g, bool horiz) { draw_gradient_rect(vec2(PX(x), PX(y)), px_size(x, y, w, h), g, 0.0, horiz); }
void tri(float64 x1, float64 y1, float64 x2, float64 y2, float64 x3, float64 y3, color c, float64 th, bool fill) {
    draw_triangle(vec2(PS(x1), PS(y1)), vec2(PS(x2), PS(y2)), vec2(PS(x3), PS(y3)), c, th * uk(), fill);
}
void clip(float64 x, float64 y, float64 w, float64 h) { clip_push(vec2(PX(x), PX(y)), px_size(x, y, w, h)); }
void tf(const std::string& s, float64 x, float64 y, color c, int64 f) { draw_text(s, vec2(PX(x), PX(y)), ua(c), f, 0, color(0, 0, 0, 0), 0.0); }
float64 tfw(const std::string& s, int64 f) { vec2 v = get_text_size(f, s); return v.x / uk(); }
void acc_bar(float64 x, float64 y, float64 w, float64 h, float64 a) {
    if (w <= 0.5) return;
    std::vector<color> g = {uaa(M_ACC, a), uaa(M_ACC2, a)};
    grad(x, y, w, h, g, true);
}
color hsvc(float64 h, float64 s, float64 v, float64 a) {
    float64 hh = h - floor(h);
    float64 i = floor(hh * 6.0);
    float64 f = hh * 6.0 - i;
    float64 p = v * (1.0 - s); float64 q = v * (1.0 - f * s); float64 t = v * (1.0 - (1.0 - f) * s);
    float64 r = v; float64 g = t; float64 b = p;
    int64 ii = static_cast<int64>(i) % 6;
    if (ii == 1) { r = q; g = v; b = p; } else if (ii == 2) { r = p; g = v; b = t; }
    else if (ii == 3) { r = p; g = q; b = v; } else if (ii == 4) { r = t; g = p; b = v; }
    else if (ii == 5) { r = v; g = p; b = q; }
    return C(r, g, b, a);
}
void top_line(float64 x, float64 y, float64 w, float64 h, float64 a) {
    if (S("ui_rainbow")) {
        int64 n = 6;
        float64 sw = w / static_cast<float64>(n);
        float64 t0 = g_time * 0.08;
        for (int64 i = 0; i < n; i++) {
            std::vector<color> g = {hsvc(t0 + static_cast<float64>(i) / static_cast<float64>(n), 0.55, 1.0, a * g_ui_a),
                                    hsvc(t0 + static_cast<float64>(i + 1) / static_cast<float64>(n), 0.55, 1.0, a * g_ui_a)};
            grad(x + sw * static_cast<float64>(i), y, sw + 0.5, h, g, true);
        }
    } else acc_bar(x, y, w, h, a);
}
void tcap(const std::string& s, float64 x, float64 y, color c) {
    float64 cx = x;
    for (int64 i = 0; i < s.size(); i++) {
        std::string ch = s.substr(i, 1);
        tf(ch, cx, y, c, g_f_cap);
        cx = cx + tfw(ch, g_f_cap) + 1.6;
    }
}
float64 tcapw(const std::string& s) {
    float64 w = 0.0;
    for (int64 i = 0; i < s.size(); i++) w = w + tfw(s.substr(i, 1), g_f_cap) + 1.6;
    return w;
}
std::string upper(const std::string& s) {
    std::string r = "";
    for (int64 i = 0; i < s.size(); i++) {
        int64 c = ord(s[i]);
        if (c >= 97 && c <= 122) c = c - 32;
        r += chr(c);
    }
    return r;
}
std::string lower_s(const std::string& s) {
    std::string r = "";
    for (int64 i = 0; i < s.size(); i++) {
        int64 c = ord(s[i]);
        if (c >= 65 && c <= 90) c = c + 32;
        r += chr(c);
    }
    return r;
}
bool hover_raw(float64 x, float64 y, float64 w, float64 h) {
    return g_mp.x >= x && g_mp.x <= x + w && g_mp.y >= y && g_mp.y <= y + h;
}
bool hover(float64 x, float64 y, float64 w, float64 h) {
    if (g_vp_on && !hover_raw(g_vp_x, g_vp_y, g_vp_w, g_vp_h)) return false;
    return hover_raw(x, y, w, h);
}
bool ui_free() { return g_active == 0 && g_bind.size() == 0 && g_pick.size() == 0; }

void tip_on(const std::string& key, const std::string& tip, float64 x, float64 y) {
    if (tip.size() == 0) return;
    g_tip_seen = true;
    if (g_tip_key != key) { g_tip_key = key; g_tip_t = 0.0; }
    g_tip_t = g_tip_t + g_dt;
    g_tip = tip; g_tip_x = x; g_tip_y = y;
}
void tip_mark(float64 x, float64 y) { tf("?", x, y - 7.0, M_DIM, g_f_cap); }
std::vector<std::string> wrap_lines(const std::string& s, float64 w, int64 f) {
    std::vector<std::string> out;
    std::vector<std::string> words = split(s, " ");
    std::string line = "";
    for (int64 i = 0; i < words.size(); i++) {
        std::string cand = line.size() == 0 ? words[i] : line + " " + words[i];
        if (tfw(cand, f) > w && line.size() > 0) { out.push_back(line); line = words[i]; }
        else line = cand;
    }
    if (line.size() > 0) out.push_back(line);
    return out;
}
void draw_tip() {
    if (!g_tip_seen) { g_tip_key = ""; g_tip_t = 0.0; }
    g_tip_seen = false;
    if (g_tip.size() == 0 || g_tip_t < 0.4) { g_tip = ""; return; }
    float64 a = clamp((g_tip_t - 0.4) / 0.12, 0.0, 1.0);
    std::vector<std::string> ls = wrap_lines(g_tip, 240.0, g_f_small);
    float64 w = 0.0;
    for (int64 i = 0; i < ls.size(); i++) w = max(w, tfw(ls[i], g_f_small));
    w = w + 18.0;
    float64 h = static_cast<float64>(ls.size()) * 15.0 + 12.0;
    float64 x = clamp(g_tip_x, 6.0, SW - w - 6.0);
    float64 y = g_tip_y - h - 6.0;
    if (y < 6.0) y = g_tip_y + 24.0;
    float64 pa = g_ui_a;
    g_ui_a = g_ui_a * a;
    rr(x, y, w, h, color(8, 8, 11, 250), 0.0);
    rro(x, y, w, h, M_BORDER, 0.0);
    rr(x, y, 1.0, h, M_ACC, 0.0);
    for (int64 i = 0; i < ls.size(); i++) tf(ls[i], x + 9.0, y + 6.0 + static_cast<float64>(i) * 15.0, M_SUB, g_f_small);
    g_ui_a = pa;
    g_tip = "";
}

void begin_card(const std::string& title, int64 col) {
    g_card_i++;
    g_card_col = col;
    if (col == 2) {
        g_card_x = g_col_x[0];
        g_card_y = max(g_col_y[0], g_col_y[1]);
        g_card_w = g_col_x[1] + g_col_w - g_col_x[0];
    } else {
        g_card_x = g_col_x[col]; g_card_y = g_col_y[col]; g_card_w = g_col_w;
    }
    float64 h = 40.0;
    if (g_card_h.contains(g_card_i)) h = g_card_h[g_card_i];
    rr(g_card_x, g_card_y, g_card_w, h, M_CARD, 0.0);
    rro(g_card_x, g_card_y, g_card_w, h, M_BORDER, 0.0);
    std::string t = lower_s(title);
    float64 tw = tfw(t, g_f_semi);
    rr(g_card_x + 9.0, g_card_y - 1.0, tw + 10.0, 2.0, M_BG, 0.0);
    tf(t, g_card_x + 14.0, g_card_y - 8.0, M_SUB, g_f_semi);
    g_cx = g_card_x + 12.0; g_cw = g_card_w - 24.0; g_cy = g_card_y + 13.0;
    g_ind_y.clear();
}
void end_card() {
    float64 h = g_cy - g_card_y + 6.0;
    g_card_h[g_card_i] = h;
    float64 ny = g_card_y + h + 18.0;
    if (g_card_col == 2) { g_col_y[0] = ny; g_col_y[1] = ny; }
    else g_col_y[g_card_col] = ny;
}
void ind_begin() { g_ind_y.push_back(g_cy); g_cx = g_cx + 16.0; g_cw = g_cw - 16.0; }
void ind_end() {
    int64 n = g_ind_y.size();
    if (n == 0) return;
    float64 y0 = g_ind_y[n - 1];
    g_ind_y.pop_back();
    g_cx = g_cx - 16.0; g_cw = g_cw + 16.0;
    if (g_cy - y0 > 6.0) rr(g_cx + 4.0, y0 + 2.0, 1.0, g_cy - y0 - 6.0, M_LINE, 0.0);
}
void row_bg(float64 x, float64 y, float64 w, float64 h, float64 t) { }

bool ui_check(const std::string& label, const std::string& key, const std::string& tip) {
    int64 id = sid(key);
    float64 x = g_cx; float64 y = g_cy; float64 w = g_cw;
    bool hv = hover(x - 4.0, y, w + 8.0, ROW_H - 2.0);
    if (hv && g_click && ui_free()) sv(key, gb(key) ? 0.0 : 1.0);
    bool on = gb(key);
    float64 t = anim_to(id, on ? 1.0 : 0.0, 22.0);
    float64 hh = anim_to(id + 1, hv ? 1.0 : 0.0, 20.0);
    float64 bx = x; float64 by = y + 6.0; float64 bs = 9.0;
    rr(bx, by, bs, bs, M_FIELD, 0.0);
    if (t > 0.01) {
        std::vector<color> g = {uaa(M_ACC2, t), uaa(M_ACC, t)};
        grad(bx, by, bs, bs, g, false);
    }
    rro(bx - 1.0, by - 1.0, bs + 2.0, bs + 2.0, mix(color(0, 0, 0, 255), M_DIM, hh), 0.0);
    tf(label, x + 17.0, y + 3.0, mix(mix(M_MUTED, M_SUB, hh), M_TEXT, t), g_f_body);
    if (tip.size() > 0) {
        tip_mark(x + 17.0 + tfw(label, g_f_body) + 6.0, y + 11.0);
        if (hv) tip_on(key, tip, x, y);
    }
    g_cy = g_cy + ROW_H;
    return on;
}
void ui_slider(const std::string& label, const std::string& key, float64 lo, float64 hi, float64 step, const std::string& unit, const std::string& tip) {
    int64 id = sid(key);
    float64 x = g_cx; float64 y = g_cy; float64 w = g_cw;
    float64 rowh = 32.0;
    float64 ty = y + 19.0;
    bool hv = hover(x - 4.0, y, w + 8.0, rowh - 2.0);
    bool on_track = hover(x - 4.0, ty - 6.0, w + 8.0, 14.0);
    if (on_track && g_click && ui_free()) g_active = id;
    if (hv && g_rclick && ui_free() && g_def.contains(key)) { sv(key, g_def[key]); toast(lower_s(label) + " reset"); }
    if (g_active == id) {
        if (g_down) {
            float64 f = clamp((g_mp.x - x) / w, 0.0, 1.0);
            float64 nv = lo + f * (hi - lo);
            if (step > 0.0) nv = round(nv / step) * step;
            sv(key, clamp(nv, lo, hi));
        } else g_active = 0;
    }
    float64 v = gv(key);
    float64 fa = anim_to(id, (v - lo) / (hi - lo), 24.0);
    float64 hh = anim_to(id + 1, (hv || g_active == id) ? 1.0 : 0.0, 20.0);
    tf(label, x, y + 1.0, mix(M_SUB, M_TEXT, hh), g_f_body);
    if (tip.size() > 0) {
        tip_mark(x + tfw(label, g_f_body) + 6.0, y + 9.0);
        if (hv) tip_on(key, tip, x, y);
    }
    std::string vs = std::format("{:.3f}", v);
    if (step >= 1.0) vs = std::format("{:.0f}", v);
    else if (step >= 0.1) vs = std::format("{:.1f}", v);
    else if (step >= 0.01) vs = std::format("{:.2f}", v);
    vs += unit;
    tf(vs, x + w - tfw(vs, g_f_mono_s), y + 2.0, g_active == id ? M_ACC : mix(M_MUTED, M_SUB, hh), g_f_mono_s);
    rr(x, ty, w, 5.0, M_FIELD, 0.0);
    acc_bar(x, ty, max(1.0, w * fa), 5.0, 0.75 + 0.25 * hh);
    rro(x - 1.0, ty - 1.0, w + 2.0, 7.0, color(0, 0, 0, 255), 0.0);
    if (hv && g_def.contains(key) && abs(g_def[key] - v) > 1e-9) {
        float64 dfa = clamp((g_def[key] - lo) / (hi - lo), 0.0, 1.0);
        rr(x + w * dfa - 0.5, ty - 2.0, 1.0, 9.0, M_SUB, 0.0);
    }
    g_cy = g_cy + rowh;
}
void ui_color(const std::string& label, const std::string& key) {
    float64 x = g_cx; float64 y = g_cy; float64 w = g_cw;
    bool hv = hover(x - 4.0, y, w + 8.0, ROW_H - 2.0);
    float64 hh = anim_to(sid(key) + 1, hv ? 1.0 : 0.0, 20.0);
    tf(label, x, y + 3.0, mix(M_SUB, M_TEXT, hh), g_f_body);
    color c = gcol(key);
    float64 sx = x + w - 20.0; float64 sy = y + 6.0;
    rr(sx, sy, 20.0, 9.0, color(c.r, c.g, c.b, 255), 0.0);
    rro(sx - 1.0, sy - 1.0, 22.0, 11.0, g_pick == key ? M_TEXT : color(0, 0, 0, 255), 0.0);
    if (hv && g_click && ui_free()) {
        g_pick = key;
        g_pick_x = sx - 220.0; g_pick_y = y - 10.0;
        float64 r = gv(key + "_r") / 255.0; float64 g = gv(key + "_g") / 255.0; float64 b = gv(key + "_b") / 255.0;
        float64 mx = max(r, max(g, b)); float64 mn = min(r, min(g, b)); float64 d = mx - mn;
        g_pk_v = mx;
        g_pk_s = mx <= 0.0 ? 0.0 : d / mx;
        float64 h = 0.0;
        if (d > 0.00001) {
            if (mx == r) h = fmod((g - b) / d, 6.0); else if (mx == g) h = (b - r) / d + 2.0; else h = (r - g) / d + 4.0;
            h = h / 6.0;
            if (h < 0.0) h = h + 1.0;
        }
        g_pk_h = h;
        g_click = false;
    }
    g_cy = g_cy + ROW_H;
}
std::string key_label(int64 kv) {
    if (kv <= 0) return "-";
    std::string kn = get_key_name(kv);
    if (kn.size() == 0) kn = std::format("vk{}", kv);
    return lower_s(kn);
}
void ui_key(const std::string& label, const std::string& key, const std::string& tip) {
    float64 x = g_cx; float64 y = g_cy; float64 w = g_cw;
    int64 kv = static_cast<int64>(gv(key));
    bool cap = g_bind == key;
    std::string kn = "[" + key_label(kv) + "]";
    if (cap) kn = "[...]";
    float64 kw = tfw(kn, g_f_mono_s);
    bool hv = hover(x - 4.0, y, w + 8.0, ROW_H - 2.0);
    float64 hh = anim_to(sid(key) + 1, hv ? 1.0 : 0.0, 20.0);
    if (hv && g_click && ui_free()) { g_bind = key; g_click = false; }
    if (hv && g_rclick && ui_free()) sv(key, 0.0);
    tf(label, x, y + 3.0, mix(M_SUB, M_TEXT, hh), g_f_body);
    if (tip.size() > 0) {
        tip_mark(x + tfw(label, g_f_body) + 6.0, y + 11.0);
        if (hv) tip_on(key, tip, x, y);
    }
    float64 pulse = cap ? (0.55 + 0.45 * sin(g_time * 9.0)) : 1.0;
    tf(kn, x + w - kw, y + 4.0, cap ? uaa(M_ACC, pulse) : mix(M_MUTED, M_SUB, hh), g_f_mono_s);
    if (cap) {
        std::vector<int32> ks = get_keys_down();
        for (int64 i = 0; i < ks.size(); i++) {
            int64 k = ks[i];
            if (k == 1) continue;
            if (k == 27) sv(key, 0.0); else sv(key, static_cast<float64>(k));
            g_bind = "";
            break;
        }
    }
    g_cy = g_cy + ROW_H;
}
int64 ui_seg(const std::string& label, const std::string& id, std::vector<std::string>& opts, int64 cur) {
    float64 x = g_cx; float64 y = g_cy; float64 w = g_cw;
    if (label.size() > 0) { tf(lower_s(label), x, y + 1.0, M_MUTED, g_f_small); y = y + 17.0; }
    int64 n = opts.size();
    float64 bh = 20.0;
    rr(x, y, w, bh, M_FIELD, 0.0);
    rro(x - 1.0, y - 1.0, w + 2.0, bh + 2.0, color(0, 0, 0, 255), 0.0);
    float64 sw = w / static_cast<float64>(n);
    float64 si = anim_to(sid(id), static_cast<float64>(cur), 20.0);
    rr(x + si * sw, y, sw, bh, M_FIELD2, 0.0);
    acc_bar(x + si * sw, y + bh - 1.0, sw, 1.0, 1.0);
    int64 out = cur;
    for (int64 i = 0; i < n; i++) {
        float64 ox = x + sw * static_cast<float64>(i);
        bool hv = hover(ox, y, sw, bh);
        if (hv && g_click && ui_free()) out = i;
        std::string s = lower_s(opts[i]);
        color tc = i == cur ? M_TEXT : (hv ? M_SUB : M_MUTED);
        tf(s, ox + (sw - tfw(s, g_f_small)) * 0.5, y + 3.0, tc, g_f_small);
    }
    g_cy = y + bh + 8.0;
    return out;
}
bool ui_button(const std::string& label, float64 x, float64 w, bool primary) {
    float64 y = g_cy;
    float64 h = 24.0;
    bool hv = hover(x, y, w, h);
    float64 hh = anim_to(sid(label) + 7, hv ? 1.0 : 0.0, 20.0);
    rr(x, y, w, h, mix(M_FIELD, M_FIELD2, hh), 0.0);
    rro(x - 1.0, y - 1.0, w + 2.0, h + 2.0, color(0, 0, 0, 255), 0.0);
    if (primary) acc_bar(x, y + h - 1.0, w, 1.0, 1.0);
    std::string s = lower_s(label);
    tf(s, x + (w - tfw(s, g_f_semi)) * 0.5, y + 4.0, primary ? mix(M_ACC, M_ACC2, hh) : mix(M_SUB, M_TEXT, hh), g_f_semi);
    return hv && g_click && ui_free();
}
void ui_note(const std::string& s, color c) {
    std::vector<std::string> ls = wrap_lines(s, g_cw, g_f_small);
    for (int64 i = 0; i < ls.size(); i++) { tf(ls[i], g_cx, g_cy + 1.0, c, g_f_small); g_cy = g_cy + 15.0; }
    g_cy = g_cy + 5.0;
}
void ui_kv(const std::string& k, const std::string& v, color vc) {
    tf(lower_s(k), g_cx, g_cy + 2.0, M_MUTED, g_f_body);
    tf(v, g_cx + g_cw - tfw(v, g_f_mono_s), g_cy + 3.0, vc, g_f_mono_s);
    g_cy = g_cy + 20.0;
}
void ui_soon(const std::string& label, const std::string& tip) {
    tf(label, g_cx, g_cy + 3.0, M_DIM, g_f_body);
    g_cy = g_cy + ROW_H;
}

void draw_picker() {
    if (g_pick.size() == 0) return;
    float64 w = 210.0; float64 h = 222.0;
    float64 x = clamp(g_pick_x, 6.0, SW - w - 6.0);
    float64 y = clamp(g_pick_y, 6.0, SH - h - 6.0);
    rr(x, y, w, h, color(12, 12, 15, 252), 0.0);
    rro(x, y, w, h, M_BORDER, 0.0);
    rro(x - 1.0, y - 1.0, w + 2.0, h + 2.0, color(0, 0, 0, 255), 0.0);
    top_line(x, y, w, 2.0, 1.0);
    float64 sx = x + 10.0; float64 sy = y + 12.0; float64 sw = 160.0; float64 sh = 150.0;
    std::vector<color> gh = {color(255, 255, 255, 255), hsvc(g_pk_h, 1.0, 1.0, 1.0)};
    grad(sx, sy, sw, sh, gh, true);
    std::vector<color> gv2 = {color(0, 0, 0, 0), color(0, 0, 0, 255)};
    grad(sx, sy, sw, sh, gv2, false);
    float64 hx = x + 180.0;
    std::vector<color> hb;
    for (int64 i = 0; i <= 6; i++) hb.push_back(hsvc(static_cast<float64>(i) / 6.0, 1.0, 1.0, 1.0));
    grad(hx, sy, 10.0, sh, hb, false);
    float64 ay = y + 172.0;
    float64 alpha = gv(g_pick + "_a") / 255.0;
    color cur = hsvc(g_pk_h, g_pk_s, g_pk_v, 1.0);
    std::vector<color> ab = {color(cur.r, cur.g, cur.b, 0), color(cur.r, cur.g, cur.b, 255)};
    rr(sx, ay, 180.0, 8.0, color(60, 60, 70, 255), 0.0);
    grad(sx, ay, 180.0, 8.0, ab, true);
    if (g_click && hover_raw(sx, sy, sw, sh)) g_active = -1;
    if (g_click && hover_raw(hx - 4.0, sy, 18.0, sh)) g_active = -2;
    if (g_click && hover_raw(sx, ay - 5.0, 180.0, 18.0)) g_active = -3;
    if (g_active == -1 && g_down) { g_pk_s = clamp((g_mp.x - sx) / sw, 0.0, 1.0); g_pk_v = 1.0 - clamp((g_mp.y - sy) / sh, 0.0, 1.0); }
    if (g_active == -2 && g_down) g_pk_h = clamp((g_mp.y - sy) / sh, 0.0, 0.9999);
    if (g_active == -3 && g_down) sv(g_pick + "_a", clamp((g_mp.x - sx) / 180.0, 0.0, 1.0) * 255.0);
    if ((g_active == -1 || g_active == -2 || g_active == -3) && !g_down) g_active = 0;
    if (g_active == -1 || g_active == -2) {
        color nc = hsvc(g_pk_h, g_pk_s, g_pk_v, 1.0);
        sv(g_pick + "_r", static_cast<float64>(nc.r)); sv(g_pick + "_g", static_cast<float64>(nc.g)); sv(g_pick + "_b", static_cast<float64>(nc.b));
    }
    rro(sx + g_pk_s * sw - 3.0, sy + (1.0 - g_pk_v) * sh - 3.0, 6.0, 6.0, color(255, 255, 255, 255), 0.0);
    rr(hx - 2.0, sy + g_pk_h * sh - 1.0, 14.0, 2.0, color(255, 255, 255, 255), 0.0);
    rr(sx + alpha * 180.0 - 1.0, ay - 2.0, 2.0, 12.0, color(255, 255, 255, 255), 0.0);
    color fc = gcol(g_pick);
    rr(sx, y + 192.0, 20.0, 18.0, color(fc.r, fc.g, fc.b, 255), 0.0);
    std::string hexs = std::format("#{:02x}{:02x}{:02x}", static_cast<int64>(fc.r), static_cast<int64>(fc.g), static_cast<int64>(fc.b));
    tf(hexs, sx + 28.0, y + 194.0, M_SUB, g_f_mono_s);
    std::string as = std::format("{:.0f}%", alpha * 100.0);
    tf(as, sx + 180.0 - tfw(as, g_f_mono_s), y + 194.0, M_MUTED, g_f_mono_s);
    if (g_click && g_active == 0 && !hover_raw(x - 4.0, y - 4.0, w + 8.0, h + 8.0)) g_pick = "";
}

void icon_arc(float64 cx, float64 cy, float64 r, float64 a0, float64 a1, color k, float64 th) {
    int64 seg = 14;
    float64 px = cx + cos(a0) * r; float64 py = cy + sin(a0) * r;
    for (int64 s = 1; s <= seg; s++) {
        float64 a = a0 + (a1 - a0) * static_cast<float64>(s) / static_cast<float64>(seg);
        float64 nx = cx + cos(a) * r; float64 ny = cy + sin(a) * r;
        ln(px, py, nx, ny, k, th);
        px = nx; py = ny;
    }
}
void icon(int64 i, float64 cx, float64 cy, color c) {
    color k = ua(c);
    color soft = uaa(c, 0.45);
    if (i == 0) {
        circ(cx - 5.5, cy + 3.5, 3.2, k, 1.4);
        for (int64 s = 1; s <= 5; s++) {
            float64 t = static_cast<float64>(s) / 6.0;
            float64 x = cx - 3.0 + 10.0 * t;
            float64 y = cy + 1.0 - 14.0 * t * (1.0 - t) * 1.6 + 6.0 * t * t;
            fcirc(x, y, 1.0, s == 5 ? k : soft);
        }
        ln(cx + 3.0, cy + 7.5, cx + 9.5, cy + 7.5, k, 1.3);
        ln(cx + 4.5, cy + 5.8, cx + 8.0, cy + 5.8, soft, 1.0);
    } else if (i == 1) {
        icon_arc(cx, cy, 7.5, 2.36, 7.07, soft, 1.4);
        icon_arc(cx, cy, 7.5, 2.36, 5.5, k, 2.0);
        ln(cx, cy, cx + cos(5.5) * 5.0, cy + sin(5.5) * 5.0, k, 1.6);
        fcirc(cx, cy, 1.6, k);
    } else if (i == 2) {
        ln(cx - 9.0, cy + 2.5, cx - 9.0, cy - 0.5, k, 1.4);
        ln(cx - 9.0, cy - 0.5, cx - 4.5, cy - 1.0, k, 1.4);
        ln(cx - 4.5, cy - 1.0, cx - 1.5, cy - 5.0, k, 1.4);
        ln(cx - 1.5, cy - 5.0, cx + 4.0, cy - 5.0, k, 1.4);
        ln(cx + 4.0, cy - 5.0, cx + 7.0, cy - 1.0, k, 1.4);
        ln(cx + 7.0, cy - 1.0, cx + 9.5, cy + 0.2, k, 1.4);
        ln(cx + 9.5, cy + 0.2, cx + 9.5, cy + 2.5, k, 1.4);
        ln(cx - 2.6, cy + 2.5, cx + 2.6, cy + 2.5, k, 1.4);
        circ(cx - 5.2, cy + 3.2, 2.5, k, 1.4);
        circ(cx + 5.2, cy + 3.2, 2.5, k, 1.4);
    } else if (i == 3) {
        rrt(cx - 9.5, cy - 5.0, 19.0, 10.5, k, 1.4, 4.5);
        ln(cx - 7.2, cy, cx - 2.8, cy, k, 1.5);
        ln(cx - 5.0, cy - 2.2, cx - 5.0, cy + 2.2, k, 1.5);
        fcirc(cx + 4.0, cy - 1.4, 1.2, k);
        fcirc(cx + 6.6, cy + 1.2, 1.2, k);
    } else if (i == 4) {
        rrt(cx - 6.0, cy - 6.0, 12.0, 12.0, k, 1.4, 2.0);
        rr(cx - 2.2, cy - 2.2, 4.4, 4.4, c, 0.5);
        for (int64 p = -1; p <= 1; p++) {
            float64 o = static_cast<float64>(p) * 3.5;
            ln(cx + o, cy - 6.0, cx + o, cy - 9.0, k, 1.3); ln(cx + o, cy + 6.0, cx + o, cy + 9.0, k, 1.3);
            ln(cx - 6.0, cy + o, cx - 9.0, cy + o, k, 1.3); ln(cx + 6.0, cy + o, cx + 9.0, cy + o, k, 1.3);
        }
    } else {
        circ(cx, cy, 5.2, k, 1.5);
        circ(cx, cy, 2.0, k, 1.4);
        for (int64 s = 0; s < 8; s++) {
            float64 a = static_cast<float64>(s) * 0.785398 + 0.3927;
            ln(cx + cos(a) * 5.0, cy + sin(a) * 5.0, cx + cos(a) * 8.0, cy + sin(a) * 8.0, k, 2.6);
        }
    }
}

void od_panel(float64 x, float64 y, float64 w, float64 h, float64 a) {
    float64 pa = g_ui_a;
    g_ui_a = a;
    rr(x, y, w, h, color(10, 10, 13, 248), 0.0);
    rro(x, y, w, h, M_BORDER, 0.0);
    rro(x - 1.0, y - 1.0, w + 2.0, h + 2.0, color(0, 0, 0, 200), 0.0);
    top_line(x, y, w, 1.0, 1.0);
    g_ui_a = pa;
}

std::string fmt1(float64 v) { return std::format("{:.1f}", v); }
float64 g_left_y = 44.0;
float64 left_slot(float64 h) { float64 y = g_left_y; g_left_y = g_left_y + h + 6.0; return y; }

void draw_prediction() {
    int64 n = g_px.size();
    if (n < 2) return;
    bool goal_only = S("pr_goalonly");
    if (goal_only && g_goal_step < 0) return;
    color base = gcol("pr_col");
    float64 th = gv("pr_width");
    bool fade = S("pr_fade");
    int64 stride = 2;
    float64 lx = 0.0; float64 ly = 0.0; bool lok = false;
    for (int64 i = 0; i < n; i = i + stride) {
        float64 sx = 0.0; float64 sy = 0.0;
        bool ok = proj(g_px[i], g_py[i], g_pz[i], sx, sy);
        if (ok && lok) {
            float64 t = static_cast<float64>(i) / static_cast<float64>(n);
            float64 a = 1.0;
            if (fade) a = clamp(min(t * 12.0, 1.0) * (1.0 - t * 0.85), 0.05, 1.0);
            ln(lx, ly, sx, sy, wmul(base, a), th);
        }
        lx = sx; ly = sy; lok = ok;
    }
    if (S("pr_bounces")) {
        for (int64 k = 0; k < g_pbounce.size(); k++) {
            int64 i = g_pbounce[k];
            float64 sx = 0.0; float64 sy = 0.0;
            if (proj(g_px[i], g_py[i], g_pz[i], sx, sy)) { fcirc(sx, sy, 3.5, wmul(base, 0.9)); circ(sx, sy, 5.5, color(0, 0, 0, 120), 1.0); }
        }
    }
    if (S("pr_land") && g_land_step >= 0) {
        int64 i = g_land_step;
        ring3(g_px[i], g_py[i], 2.0, 0.0, 0.0, 1.0, BALL_R, wmul(base, 0.8), 1.5, 28);
        float64 sx = 0.0; float64 sy = 0.0;
        if (proj(g_px[i], g_py[i], 2.0, sx, sy)) txtc(fmt1(static_cast<float64>(i + 1) * SIM_DT) + "s", sx, sy + 6.0, wmul(base, 0.9), g_f_tiny);
    }
    if (g_goal_step >= 0) {
        int64 i = g_goal_step;
        bool ours = (g_goal_side < 0 && g_local_team == 0) || (g_goal_side > 0 && g_local_team == 1);
        color gc = M_ACC;
        ring3(g_px[i], g_py[i], g_pz[i], 0.0, 1.0, 0.0, BALL_R, gc, 2.0, 28);
    }
}

void draw_goal_banner() {
    if (!S("pr_goalwarn") || g_goal_step < 0) return;
    bool ours = (g_goal_side < 0 && g_local_team == 0) || (g_goal_side > 0 && g_local_team == 1);
    float64 t = static_cast<float64>(g_goal_step + 1) * SIM_DT;
    std::string s = ours ? "on target  |  your net  " + fmt1(t) + "s" : "on target  |  their net  " + fmt1(t) + "s";
    color c = M_ACC;
    float64 w = tfw(s, g_f_mono) + 30.0;
    float64 x = 12.0; float64 y = left_slot(24.0);
    od_panel(x, y, w, 24.0, 1.0);
    rr(x, y, 2.0, 24.0, c, 0.0);
    tf(s, x + 16.0, y + 4.0, c, g_f_mono);
}

void draw_intercept() {
    if (g_ic_step < 0) return;
    int64 i = g_ic_step;
    color c = gcol("ic_col");
    float64 k = gv("ic_size");
    ring3(g_px[i], g_py[i], g_pz[i], 0.0, 0.0, 1.0, BALL_R * 1.05 * k, c, 2.0, 32);
    if (!g_ic_air) ring3(g_px[i], g_py[i], 2.0, 0.0, 0.0, 1.0, 60.0 * k, wmul(c, 0.6), 1.5, 24);
    else line3(g_px[i], g_py[i], g_pz[i], g_px[i], g_py[i], 2.0, wmul(c, 0.4), 1.0);
    if (S("ic_label")) {
        float64 sx = 0.0; float64 sy = 0.0;
        if (proj(g_px[i], g_py[i], g_pz[i] + BALL_R + 30.0, sx, sy)) {
            float64 t = static_cast<float64>(i + 1) * SIM_DT;
            txtc((g_ic_air ? "AIR " : "") + fmt1(t) + "s", sx, sy - 8.0, c, g_f_label);
        }
    }
}

void draw_boost_timers(int64 now) {
    if (!S("bt_on")) return;
    color c = gcol("bt_col");
    float64 k = gv("bt_size");
    float64 maxd = gv("bt_maxdist");
    g_pad_m.lock();
    for (int64 i = 0; i < g_pads.size(); i++) {
        Pad p = g_pads[i];
        if (!p.big && !S("bt_small")) continue;
        float64 dx = p.x - cam_x; float64 dy = p.y - cam_y;
        if (dx * dx + dy * dy > maxd * maxd) continue;
        float64 sx = 0.0; float64 sy = 0.0;
        if (!proj(p.x, p.y, p.z + gv("bt_z"), sx, sy)) continue;
        if (!p.picked) {
            if (S("bt_avail") && p.big) fcirc(sx, sy, 3.0 * k, wmul(c, 0.55));
            continue;
        }
        float64 left = p.delay - static_cast<float64>(now - p.t_pick) / 1000.0;
        float64 r = (p.big ? 14.0 : 10.0) * k;
        if (S("bt_circle")) {
            fcirc(sx, sy, r + 2.0, color(10, 11, 14, 170));
            if (p.known && left > 0.0) {
                float64 frac = clamp(left / p.delay, 0.0, 1.0);
                int64 seg = 28;
                float64 a0 = -1.5707963;
                float64 pxx = sx + cos(a0) * r; float64 pyy = sy + sin(a0) * r;
                int64 lim = static_cast<int64>(static_cast<float64>(seg) * frac);
                for (int64 s = 1; s <= lim; s++) {
                    float64 a = a0 + 6.283185307 * static_cast<float64>(s) / static_cast<float64>(seg);
                    float64 nx = sx + cos(a) * r; float64 ny = sy + sin(a) * r;
                    ln(pxx, pyy, nx, ny, c, 2.2 * k);
                    pxx = nx; pyy = ny;
                }
            } else circ(sx, sy, r, wmul(c, 0.4), 1.5);
        }
        if (S("bt_text")) {
            std::string s = "?";
            if (p.known) s = left > 0.0 ? std::format("{:.0f}", ceil(left)) : "0";
            int64 f = p.big ? g_f_label : g_f_tiny;
            txtc(s, sx, sy - (p.big ? 9.0 : 7.0), C(1.0, 1.0, 1.0, 0.95), f);
        }
    }
    g_pad_m.unlock();
}

void draw_enemy_boost() {
    if (!S("eb_on")) return;
    for (int64 i = 0; i < g_cars.size(); i++) {
        CarS c = g_cars[i];
        if (c.local) continue;
        if (!S("eb_team") && c.team == g_local_team) continue;
        if (c.boost < 0.0) continue;
        float64 sx = 0.0; float64 sy = 0.0;
        if (!proj(c.px, c.py, c.pz + gv("eb_z"), sx, sy)) continue;
        float64 w = gv("eb_w"); float64 h = 6.0;
        color tc = c.team == 0 ? C(0.25, 0.55, 1.0, 1.0) : C(1.0, 0.55, 0.15, 1.0);
        float64 x = sx - w * 0.5; float64 y = sy;
        draw_rect_filled(vec2(x - 1.0, y - 1.0), vec2(w + 2.0, h + 2.0), color(8, 9, 12, 200), 3.0, 0);
        draw_rect_filled(vec2(x, y), vec2(max(2.0, w * clamp(c.boost / 100.0, 0.0, 1.0)), h), tc, 2.5, 0);
        if (S("eb_text")) txtc(std::format("{:.0f}", c.boost), sx, y + h + 2.0, C(1.0, 1.0, 1.0, 0.95), g_f_tiny);
        if (S("eb_names") && c.name.size() > 0) txtc(c.name, sx, y - 17.0, C(0.9, 0.92, 0.95, 0.9), g_f_tiny);
    }
}

void draw_enemy_inputs() {
    if (!S("ei_on")) return;
    for (int64 i = 0; i < g_cars.size(); i++) {
        CarS c = g_cars[i];
        if (c.local || !valid_ptr(c.a)) continue;
        if (!S("ei_team") && c.team == g_local_team) continue;
        float64 sx = 0.0; float64 sy = 0.0;
        if (!proj(c.px, c.py, c.pz + gv("eb_z") + 34.0, sx, sy)) continue;
        uint32 raw = g_g.ru32(c.a + V_REP_THROTTLE);
        uint32 fl = g_g.ru32(c.a + V_FLAGS);
        float64 th = (static_cast<float64>(raw & 0xFFu) - 128.0) / 127.0;
        float64 st = (static_cast<float64>((raw >> 8) & 0xFFu) - 128.0) / 127.0;
        bool hb = (fl & 0x2u) != 0; bool dj = (fl & 0x8u) != 0; bool gnd = (fl & 0x10u) != 0;
        float64 w = 46.0;
        draw_rect_filled(vec2(sx - w * 0.5 - 1.0, sy - 1.0), vec2(w + 2.0, 6.0), color(8, 9, 12, 200), 3.0, 0);
        draw_rect_filled(vec2(sx + st * (w * 0.5 - 3.0) - 3.0, sy), vec2(6.0, 4.0), C(0.95, 0.95, 1.0, 1.0), 2.0, 0);
        color tc = th > 0.15 ? C(0.35, 0.9, 0.45, 1.0) : (th < -0.15 ? C(1.0, 0.4, 0.35, 1.0) : C(0.6, 0.62, 0.68, 0.9));
        std::string s = th > 0.15 ? "GAS" : (th < -0.15 ? "REV" : "-");
        if (hb) s = s + "  DRIFT";
        txtc(s, sx, sy - 16.0, tc, g_f_tiny);
        if (S("ei_flip") && !gnd) txtc(dj ? "NO FLIP" : "HAS FLIP", sx, sy + 7.0, dj ? C(1.0, 0.4, 0.35, 1.0) : C(0.35, 0.9, 0.45, 1.0), g_f_tiny);
    }
}

void draw_hitboxes() {
    if (!S("hb_on")) return;
    color col = gcol("hb_col");
    for (int64 i = 0; i < g_cars.size(); i++) {
        CarS c = g_cars[i];
        if (c.local) continue;
        if (!S("hb_team") && c.team == g_local_team) continue;
        if (S("hb_gate") && g_ball_ok) {
            float64 dx = c.px - g_bx; float64 dy = c.py - g_by; float64 dz = c.pz - g_bz;
            if (dx * dx + dy * dy + dz * dz > gv("hb_gate_d") * gv("hb_gate_d")) continue;
        }
        float64 x = c.qx; float64 y = c.qy; float64 z = c.qz; float64 w = c.qw;
        float64 fx = 1.0 - 2.0 * (y * y + z * z); float64 fy = 2.0 * (x * y + w * z); float64 fz = 2.0 * (x * z - w * y);
        float64 rx = 2.0 * (x * y - w * z); float64 ry = 1.0 - 2.0 * (x * x + z * z); float64 rz = 2.0 * (y * z + w * x);
        float64 ux = 2.0 * (x * z + w * y); float64 uy = 2.0 * (y * z - w * x); float64 uz = 1.0 - 2.0 * (x * x + y * y);
        float64 ox = c.px + fx * 13.9 + ux * 20.8; float64 oy = c.py + fy * 13.9 + uy * 20.8; float64 oz = c.pz + fz * 13.9 + uz * 20.8;
        float64 hl = 59.0; float64 hw = 42.1; float64 hh = 18.1;
        std::vector<float64> sx; std::vector<float64> sy; std::vector<bool> ok;
        for (int64 k = 0; k < 8; k++) {
            float64 a = (k & 1) != 0 ? hl : -hl;
            float64 b = (k & 2) != 0 ? hw : -hw;
            float64 d = (k & 4) != 0 ? hh : -hh;
            float64 px = 0.0; float64 py = 0.0;
            bool o = proj(ox + fx * a + rx * b + ux * d, oy + fy * a + ry * b + uy * d, oz + fz * a + rz * b + uz * d, px, py);
            sx.push_back(px); sy.push_back(py); ok.push_back(o);
        }
        std::vector<int64> e = {0, 1, 2, 3, 4, 5, 6, 7, 0, 2, 1, 3, 4, 6, 5, 7, 0, 4, 1, 5, 2, 6, 3, 7};
        for (int64 k = 0; k < 24; k = k + 2) {
            int64 a = e[k]; int64 b = e[k + 1];
            if (ok[a] && ok[b]) ln(sx[a], sy[a], sx[b], sy[b], col, 1.5);
        }
    }
}

void draw_bot_target() {
    if (!S("bt_marker") || !g_bt_on || !g_bot_active) return;
    color c = M_ACC;
    ring3(g_bt_x, g_bt_y, g_bt_z, 0.0, 0.0, 1.0, 34.0, c, 2.0, 20);
    float64 sx = 0.0; float64 sy = 0.0;
    if (proj(g_bt_x, g_bt_y, g_bt_z, sx, sy)) {
        ln(sx - 6.0, sy, sx + 6.0, sy, c, 1.5);
        ln(sx, sy - 6.0, sx, sy + 6.0, c, 1.5);
        txtc(bot_state_get(), sx, sy + 14.0, c, g_f_tiny);
    }
    if (g_local_idx >= 0) {
        CarS me = g_cars[g_local_idx];
        line3(me.px, me.py, me.pz, g_bt_x, g_bt_y, g_bt_z, wmul(c, 0.45), 1.2);
    }
}

void draw_autopilot_pill() {
    if (!S("nn_hud") || !g_bot_active || g_last_kind != 40) return;
    std::string s = "autopilot  |  Odyssey_Model" + std::format("  |  {:.1f} ms", g_nn_ms);
    float64 w = tfw(s, g_f_mono) + 34.0;
    float64 x = 12.0; float64 y = left_slot(24.0);
    od_panel(x, y, w, 24.0, 1.0);
    float64 pulse = 0.5 + 0.5 * sin(static_cast<float64>(now_ms()) / 160.0);
    fcirc(x + 13.0, y + 12.0, 3.0, wmul(M_ACC, 0.4 + 0.6 * pulse));
    tf(s, x + 24.0, y + 4.0, color(214, 214, 224, 255), g_f_mono);
    tf("autopilot", x + 24.0, y + 4.0, M_ACC, g_f_mono);
}

void draw_reset_banner() {
    int64 age = now_ms() - g_reset_t;
    if (age < 0 || age > 1600) return;
    float64 a = age < 120 ? static_cast<float64>(age) / 120.0 : clamp((1600.0 - static_cast<float64>(age)) / 500.0, 0.0, 1.0);
    std::string s = std::format("flip reset  x{}", g_reset_count);
    float64 w = tfw(s, g_f_mono) + 30.0;
    float64 x = SW * 0.5 - w * 0.5; float64 y = SH * 0.62;
    od_panel(x, y, w, 26.0, a);
    float64 pa = g_ui_a; g_ui_a = a;
    tf(s, x + 15.0, y + 5.0, M_ACC, g_f_mono);
    g_ui_a = pa;
}

void draw_hud() {
    if (!S("hud_on")) return;
    float64 x = 24.0; float64 y = SH * 0.5 - 40.0;
    std::vector<std::string> lines;
    if (S("hud_ball") && g_ball_ok) {
        float64 bs = sqrt(g_bvx * g_bvx + g_bvy * g_bvy + g_bvz * g_bvz);
        lines.push_back(std::format("ball  {:.0f} km/h", bs * 0.036));
    }
    if (S("hud_self") && g_local_idx >= 0) {
        CarS c = g_cars[g_local_idx];
        float64 sp = sqrt(c.vx * c.vx + c.vy * c.vy + c.vz * c.vz);
        lines.push_back(std::format("car   {:.0f} km/h{}", sp * 0.036, c.sonic ? "  SONIC" : ""));
        lines.push_back(std::format("boost {:.0f}", c.boost));
    }
    if (S("hud_time") && g_ic_step >= 0) lines.push_back("reach " + fmt1(static_cast<float64>(g_ic_step + 1) * SIM_DT) + "s" + (g_ic_air ? " (air)" : ""));
    for (int64 i = 0; i < lines.size(); i++) txts(lines[i], x, y + static_cast<float64>(i) * 18.0, C(0.92, 0.93, 0.96, 0.92), g_f_label);
}

void page_prediction(int64 sub) {
    begin_card("Ball prediction", 0);
    if (ui_check("Enable", "pr_on", "Simulates the ball forward at 120 Hz against the arena walls, ramps, corners and goals.")) {
        ind_begin();
        std::vector<std::string> mo = {"Full path", "Only in goal"};
        int64 m = ui_seg("", "pr_mode", mo, gb("pr_goalonly") ? 1 : 0);
        sv("pr_goalonly", m == 1 ? 1.0 : 0.0);
        ui_slider("Seconds to predict", "pr_secs", 0.5, 6.0, 0.1, "s", "");
        ui_slider("Line width", "pr_width", 1.0, 5.0, 0.1, "", "");
        ui_check("Fade in / out", "pr_fade", "");
        ui_check("Bounce markers", "pr_bounces", "");
        ui_check("Landing spot", "pr_land", "Ring on the floor where the ball comes down first, with the time.");
        ui_color("Path color", "pr_col");
        ind_end();
    }
    end_card();
    begin_card("Intercept", 1);
    if (ui_check("Draw intercept", "ic_on", "The first point on the path your car can reach, from your speed and boost. Ground or aerial.")) {
        ind_begin();
        ui_check("Time label", "ic_label", "");
        ui_slider("Marker size", "ic_size", 0.5, 2.0, 0.05, "x", "");
        ui_color("Marker color", "ic_col");
        ind_end();
    }
    end_card();
    begin_card("Alerts", 1);
    ui_check("Ball on target banner", "pr_goalwarn", "Top-of-screen banner when the predicted path ends in a net: red for yours, green for theirs.");
    end_card();
    begin_card("Game reads", 0);
    if (ui_check("Opponent commit glow", "oc_on", "Ring under the opponent who reaches the ball first, with their time. Red when they beat you there, amber when you are first.")) {
        ind_begin();
        ui_slider("Show within", "oc_secs", 0.5, 4.0, 0.1, "s", "Only when that opponent is this close to the ball.");
        ind_end();
    }
    ui_check("Rotation helper", "rot_on", "2v2 / 3v3: your role by time-to-ball inside your team (1st man challenge, 2nd support, 3rd back post), with a back-post marker.");
    ui_check("Kickoff caller", "ko_on", "Calls each opponent's kickoff ~0.35 s after they move: GO, FAKE, cheat or boost.");
    if (ui_check("Shot line", "sl_on", "Where the ball goes if you hit it now along car to ball. Green when it lines up with their net. Ignores wall bounces.")) {
        ind_begin();
        ui_slider("Show within", "sl_dist", 500.0, 4000.0, 50.0, " uu", "Only when your car is this close to the ball.");
        ind_end();
    }
    end_card();
    begin_card("Accuracy", 1);
    ui_kv("Error after 1 s", g_pred_err < 0.0 ? "measuring" : std::format("{:.0f} uu", g_pred_err), g_pred_err < 0.0 ? M_MUTED : (g_pred_err < 60.0 ? M_OK : M_WARN));
    ui_note("Live check: every 0.1 s the 1-second point is stored and compared to where the ball really is a second later. Car touches make it jump.", M_DIM);
    end_card();
}

void page_boost(int64 sub) {
    begin_card("Boost timers", 0);
    if (ui_check("Enable", "bt_on", "Respawn countdown over each pad that was taken. Big pads 10 s, small pads 4 s.")) {
        ind_begin();
        ui_check("Small pads too", "bt_small", "");
        ui_check("Mark available big pads", "bt_avail", "");
        ui_check("Circle", "bt_circle", "");
        ui_check("Countdown text", "bt_text", "");
        ui_slider("Size", "bt_size", 0.6, 2.0, 0.05, "x", "");
        ui_slider("Height", "bt_z", 0.0, 300.0, 5.0, "", "");
        ui_slider("Max distance", "bt_maxdist", 1000.0, 12000.0, 250.0, "", "");
        ui_color("Color", "bt_col");
        ind_end();
    }
    end_card();
    begin_card("Enemy boost", 1);
    if (ui_check("Enable", "eb_on", "Bar over each car from its replicated boost amount.")) {
        ind_begin();
        ui_check("Teammates too", "eb_team", "");
        ui_check("Amount text", "eb_text", "");
        ui_check("Names", "eb_names", "");
        ui_slider("Bar width", "eb_w", 30.0, 140.0, 1.0, "", "");
        ui_slider("Height", "eb_z", 60.0, 300.0, 5.0, "", "");
        ind_end();
    }
    if (ui_check("Opponent inputs", "ei_on", "Shows what each opponent is doing right now above their car: gas or reverse, where they steer, drifting, and in the air whether they still have their flip. Read only.")) {
        ind_begin();
        ui_check("Teammates too", "ei_team", "");
        ui_check("Flip status in the air", "ei_flip", "");
        ind_end();
    }
    end_card();
}

void page_cars(int64 sub) {
    begin_card("Player MMR", 1);
    if (ui_check("Show player MMR", "mmr_on", "Rank and MMR of every player, read from the game's own skill cache like BakkesMod. Shows the ranked rating for the mode you are in (1v1 Duel, 2v2 Doubles, 3v3 Standard). Other players appear once the game has synced them (a few seconds into an online match).")) {
        ind_begin();
        ui_check("Only while holding Tab", "mmr_tab", "Scoreboard panel with every player while Tab (the in-game scoreboard key) is held. Off = always shown.");
        ui_check("Rank above cars", "mmr_cars", "Short rank + MMR above each other car.");
        ui_note(g_mmr_status, M_DIM);
        ind_end();
    }
    if (ui_check("Lobby scout", "sc_on", "A panel with what the game sends about every player: their camera settings, steering and air sensitivity, deadzone, who is in a party together, and AWAY when someone is alt-tabbed or in a menu. Read only.")) {
        ind_begin();
        ui_check("Only while holding Tab", "sc_tab", "");
        ind_end();
    }
    end_card();
    begin_card("Hitboxes", 0);
    if (ui_check("Enemy hitboxes", "hb_on", "Octane-sized hitbox drawn over enemy cars, so you can read challenges behind the ball.")) {
        ind_begin();
        ui_check("Teammates too", "hb_team", "");
        if (ui_check("Only near the ball", "hb_gate", "")) { ind_begin(); ui_slider("Distance", "hb_gate_d", 300.0, 1200.0, 10.0, "", ""); ind_end(); }
        ui_color("Color", "hb_col");
        ind_end();
    }
    end_card();
    begin_card("HUD", 1);
    if (ui_check("Info HUD", "hud_on", "")) {
        ind_begin();
        ui_check("Ball speed", "hud_ball", "");
        ui_check("Your speed + boost", "hud_self", "");
        ui_check("Time to reach the ball", "hud_time", "");
        ind_end();
    }
    end_card();
}

void page_bots(int64 sub) {
    if (sub == 0) {
        begin_card("Aerial bot", 0);
        if (ui_check("Enable", "ab_on", "Hold the key: picks the first ball you can reach in the air, jumps, flies the intercept and touches it.")) {
            ind_begin();
            ui_key("Hold key", "ab_key", "");
            std::vector<std::string> mo = {"Normal", "Flip reset", "Double reset", "Breezi"};
            int64 m = ui_seg("Final orientation", "ab_mode_seg", mo, static_cast<int64>(gv("ab_mode")));
            sv("ab_mode", static_cast<float64>(m));
            if (m == 2) {
                ui_note("Double reset (beta): hold the key with the ball in the air or going up a wall. Soft wheels-first touch for reset 1, spends the flip, flies back for reset 2, then shoots. Skips reset 2 and shoots when the ball would drop first.", M_DIM);
                ui_slider("Touch speed, reset 1", "dr_soft", 150.0, 600.0, 10.0, " uu/s", "How fast the wheels close on the ball. Softer keeps the ball close for reset 2 but takes longer.");
                ui_slider("Touch speed, reset 2", "dr_firm", 200.0, 900.0, 10.0, " uu/s", "");
                ui_check("Debug log", "dr_log", "Prints every state change and why an attempt ended to the Perception console.");
                ui_note(std::format("tries {}  |  reset 1: {}  |  reset 2: {}  |  shots {}", g_dr_tries, g_dr_r1, g_dr_r2, g_dr_shots), M_DIM);
                if (g_dr_last_result.size() > 0) ui_note("last: " + g_dr_last_result, M_DIM);
            }
            if (m == 3) {
                ui_note("Breezi (beta): get the ball on your roof (free play: Start Dribble), point roughly at their goal and hold the key. It takes the dribble, lines up, rolls the ball to the hood, spins like a top under the ball, then mustys it.", M_DIM);
                std::vector<std::string> bst = {"Top spin", "Corkscrew", "Spin + musty", "Roll tornado"};
                int64 bsi = ui_seg("Style", "bz_style_seg", bst, static_cast<int64>(gv("bz_style")));
                sv("bz_style", static_cast<float64>(bsi));
                ui_check("Debug log", "dr_log", "Prints every state change and the flick result to the Perception console.");
                ui_note(std::format("tries {}  |  flicks {}  |  best flick +{:.0f} uu/s", g_bz_tries, g_bz_flicks, g_bz_best), M_DIM);
                if (g_bz_result.size() > 0) ui_note("last: " + g_bz_result, M_DIM);
            }
            ui_check("Aim at goal", "ab_goal", "Contact point is chosen so the ball leaves toward the enemy net.");
            ui_check("Auto boost", "ab_autoboost", "Boosts only when the car faces the needed direction. Your own boost always passes through.");
            ui_check("Dodge into the ball", "ab_dodge", "Normal mode: front flip right at contact for a harder hit.");
            ui_check("Auto drive", "ab_drive", "When nothing is reachable yet, drives toward where the ball comes down.");
            ui_check("Fast aerial", "ab_fast", "Jump, hold, then a neutral-stick double jump: +292 uu/s at takeoff, reaches far more balls.");
            ui_slider("Plan margin", "ab_margin", 0.5, 0.95, 0.01, "x", "Share of the car's boost acceleration a plan may need. Lower = safer touches, fewer balls go for.");
            ui_slider("Final orientation time", "ab_final", 0.05, 0.6, 0.01, "s", "How long before contact the car turns into its final pose.");
            ui_slider("Turn strength", "ab_turn", 0.4, 2.0, 0.05, "x", "");
            ind_end();
        }
        end_card();
        begin_card("Strike", 1);
        if (ui_check("Enable", "st_on", "Hold the key: ground or air, whichever touch comes first, aimed with the aerial settings.")) {
            ind_begin();
            ui_key("Hold key", "st_key", "");
            ui_check("Dodge on ground hits", "st_dodge", "");
            ind_end();
        }
        end_card();
        begin_card("Air dribble (beta)", 1);
        if (ui_check("Enable", "ad_on", "Hold the key after a touch: keeps the car under the ball and steers the carry toward goal.")) {
            ind_begin();
            ui_key("Hold key", "ad_key", "");
            ind_end();
        }
        end_card();
        begin_card("Bot status", 1);
        ui_kv("State", bot_state_get(), g_bot_active ? M_OK : M_MUTED);
        ui_check("Target marker", "bt_marker", "Draws where the active bot is going.");
        end_card();
    } else {
        begin_card("Demolition bot", 0);
        if (ui_check("Enable", "dm_on", "Hold the key: chases the nearest enemy ahead with pursuit prediction, boosting when lined up.")) {
            ind_begin();
            ui_key("Hold key", "dm_key", "");
            ui_check("Teammates too", "dm_team", "");
            ind_end();
        }
        end_card();
        begin_card("Demo dodge", 0);
        if (ui_check("Enable", "dd_on", "While you drive: when a supersonic opponent is about to hit you, it jumps for you so the demo goes underneath. Your steering, throttle and boost keep working during the jump. No key to hold.")) {
            ind_begin();
            ui_slider("React before impact", "dd_lead", 0.15, 0.50, 0.01, " s", "How early it jumps. Too early and they can adjust, too late and the jump has not lifted you yet. 0.30 is the default.");
            ui_note(std::format("dodged {}", g_dd_count), M_DIM);
            ind_end();
        }
        end_card();
        begin_card("Speed flip (beta)", 0);
        if (ui_check("Enable", "sf_on", "Press and hold on the ground: boost to speed, diagonal dodge, flip cancel, land straight.")) {
            ind_begin();
            ui_key("Hold key", "sf_key", "");
            std::vector<std::string> sd = {"Left", "Right"};
            int64 d = ui_seg("Direction", "sf_dir_seg", sd, gb("sf_right") ? 1 : 0);
            sv("sf_right", d == 1 ? 1.0 : 0.0);
            ui_slider("Jump at speed", "sf_speed", 200.0, 1400.0, 10.0, "", "");
            ui_slider("Diagonal", "sf_diag", 0.1, 1.0, 0.05, "", "How far off straight the dodge goes. Lower lands flatter, gains a little less.");
            ui_slider("Counter roll", "sf_roll", 0.0, 1.0, 0.05, "", "");
            ui_note("Beta: gains ~450 uu/s over boosting straight, but the car can still land on its side.", M_DIM);
            ind_end();
        }
        end_card();
        begin_card("Half flip", 0);
        if (ui_check("Enable", "hf_on", "Press and hold on the ground: back flip, cancel, roll over facing the other way.")) {
            ind_begin();
            ui_key("Hold key", "hf_key", "");
            ui_check("Roll left", "hf_left", "Which way the car rolls over after the cancel.");
            ind_end();
        }
        end_card();
        begin_card("Recovery", 1);
        if (ui_check("Enable", "rc_on", "While airborne, lands the car on its wheels facing where it is moving.")) {
            ind_begin();
            std::vector<std::string> mo = {"Hold key", "Always"};
            int64 m = ui_seg("", "rc_mode", mo, gb("rc_always") ? 1 : 0);
            sv("rc_always", m == 1 ? 1.0 : 0.0);
            if (!gb("rc_always")) ui_key("Hold key", "rc_key", "");
            ui_slider("Strength", "rc_gain", 0.3, 2.5, 0.05, "x", "");
            ind_end();
        }
        end_card();
        begin_card("Wave dash (beta)", 1);
        if (ui_check("Enable", "wd_on", "Hold while falling: nose up slightly, forward dodge right as the wheels touch.")) {
            ind_begin();
            ui_key("Hold key", "wd_key", "");
            ui_slider("Dodge lead", "wd_lead", 10.0, 120.0, 1.0, " ms", "");
            ind_end();
        }
        end_card();
        begin_card("Priority", 1);
        ui_note("If several keys are held: demo > speed / half flip > air dribble > strike > aerial > recovery / wave dash.", M_DIM);
        end_card();
    }
}

const float64 DF_DW = 320.0;
float64 g_df_scroll = 0.0;
float64 g_df_scroll_a = 0.0;

std::string df_fit(const std::string& s, float64 w, int64 f) {
    if (tfw(s, f) <= w) return s;
    std::string o = s;
    while (o.size() > 1 && tfw(o + "..", f) > w) o = o.substr(0, o.size() - 1);
    return o + "..";
}
std::string df_upper1(const std::string& s) {
    if (s.size() == 0) return "?";
    int64 ch = static_cast<int64>(s[0]) & 0xFF;
    if (ch >= 97 && ch <= 122) ch = ch - 32;
    return chr(ch);
}
color df_rank_col(const std::string& r) {
    if (r == "UR" || r == "unranked") return M_MUTED;
    if (r.find("SSL") == 0) return color(245, 245, 255, 255);
    if (r.find("GC") == 0) return color(255, 96, 96, 255);
    if (r.find("C") == 0) return color(185, 120, 255, 255);
    if (r.find("D") == 0) return color(95, 155, 255, 255);
    if (r.find("P") == 0) return color(90, 210, 225, 255);
    if (r.find("G") == 0) return color(240, 200, 85, 255);
    if (r.find("S") == 0) return color(190, 196, 212, 255);
    if (r.find("B") == 0) return color(210, 135, 75, 255);
    return M_MUTED;
}
color df_plat_col(const std::string& p) {
    if (p == "steam") return color(102, 192, 244, 255);
    if (p == "console") return color(125, 205, 130, 255);
    return color(214, 214, 224, 255);
}
color df_state_col(const std::string& st) {
    if (st == "match") return M_WARN;
    if (st == "freeplay") return color(105, 170, 255, 255);
    return M_DIM;
}
std::string df_where(const std::string& st) { if (st == "freeplay") return "free play"; if (st == "match") return "in match"; return "menus"; }

void df_people(float64 cx, float64 cy, float64 s, color c) {
    fcirc(cx + s * 0.28, cy - s * 0.30, s * 0.17, ua(wmul(c, 0.55)));
    rr(cx + s * 0.02, cy - s * 0.06, s * 0.52, s * 0.38, wmul(c, 0.55), s * 0.16);
    fcirc(cx - s * 0.16, cy - s * 0.22, s * 0.21, ua(c));
    rr(cx - s * 0.50, cy + s * 0.04, s * 0.68, s * 0.42, c, s * 0.18);
}
void df_avatar(float64 x, float64 y, float64 s, const std::string& name, int64 av) {
    int64 bmp = df_av_bitmap(av);
    if (bmp != 0) {
        draw_bitmap(bmp, vec2(PX(x), PX(y)), px_size(x, y, s, s), ua(color(255, 255, 255, 255)), false);
        rro(x, y, s, s, color(0, 0, 0, 160), 0.0);
        return;
    }
    std::vector<color> pal = {color(233, 109, 110, 255), color(110, 170, 255, 255), color(120, 210, 150, 255),
                              color(240, 190, 90, 255), color(185, 125, 255, 255), color(90, 205, 215, 255)};
    color c = pal[sid(name) % 6];
    rr(x, y, s, s, wa(c, 0.16), 0.0);
    rro(x, y, s, s, wa(c, 0.55), 0.0);
    std::string l = df_upper1(name);
    int64 f = s >= 32.0 ? g_f_head : g_f_semi;
    tf(l, x + (s - tfw(l, f)) * 0.5, y + s * 0.5 - (s >= 32.0 ? 10.0 : 8.0), c, f);
}
void df_pill(const std::string& s, float64 x, float64 y, color c) {
    if (s == "UR") { df_pill("unranked", x, y, c); return; }
    float64 w = tfw(s, g_f_cap) + 10.0;
    rr(x, y, w, 15.0, wa(c, 0.13), 0.0);
    rro(x, y, w, 15.0, wa(c, 0.40), 0.0);
    tf(s, x + 5.0, y + 0.5, c, g_f_cap);
}
float64 df_pill_w(const std::string& s) { if (s == "UR") return tfw("unranked", g_f_cap) + 10.0; return tfw(s, g_f_cap) + 10.0; }

bool df_btn(const std::string& label, float64 x, float64 y, float64 w, float64 h, int64 kind, const std::string& id) {
    bool hv = kind != 2 && kind != 4 && hover(x, y, w, h);
    float64 a = anim_to(sid("dfb" + id) + 3, hv ? 1.0 : 0.0, 20.0);
    color tc = M_SUB;
    if (kind == 0) {
        rr(x, y, w, h, wa(M_ACC, 0.10 + 0.22 * a), 0.0);
        rro(x, y, w, h, wa(M_ACC, 0.55 + 0.45 * a), 0.0);
        tc = mix(M_ACC2, M_TEXT, a);
    } else if (kind == 3 || kind == 4) {
        rr(x, y, w, h, wa(M_OK, 0.10 + 0.18 * a), 0.0);
        rro(x, y, w, h, wa(M_OK, 0.45 + 0.4 * a), 0.0);
        tc = mix(M_OK, M_TEXT, a * 0.5);
    } else if (kind == 1) {
        rr(x, y, w, h, mix(M_FIELD, M_FIELD2, a), 0.0);
        rro(x, y, w, h, mix(M_LINE, M_BORDER, a), 0.0);
        tc = mix(M_MUTED, M_TEXT, a);
    } else {
        rro(x, y, w, h, M_LINE, 0.0);
        tc = M_DIM;
    }
    tf(label, x + (w - tfw(label, g_f_semi)) * 0.5, y + h * 0.5 - 8.0, tc, g_f_semi);
    return hv && g_click && ui_free();
}
void df_switch(float64 x, float64 y, const std::string& key) {
    float64 w = 30.0; float64 h = 14.0;
    bool hv = hover(x - 4.0, y - 3.0, w + 8.0, h + 6.0);
    if (hv && g_click && ui_free()) { sv(key, S(key) ? 0.0 : 1.0); g_click = false; }
    float64 t = anim_to(sid("dfsw" + key), S(key) ? 1.0 : 0.0, 18.0);
    rr(x, y, w, h, mix(M_FIELD2, wa(M_ACC, 0.35), t), 0.0);
    rro(x, y, w, h, mix(M_BORDER, M_ACC, t), 0.0);
    rr(x + 2.0 + t * (w - 14.0), y + 2.0, 10.0, 10.0, mix(M_MUTED, M_ACC2, t), 0.0);
}
void df_chips(float64 x, float64 y, float64 w, std::vector<std::string>& opts, const std::string& key) {
    int64 n = opts.size();
    float64 gap = 3.0;
    float64 cw = (w - gap * static_cast<float64>(n - 1)) / static_cast<float64>(n);
    int64 cur = static_cast<int64>(gv(key));
    for (int64 i = 0; i < n; i++) {
        float64 cx = x + static_cast<float64>(i) * (cw + gap);
        bool sel = i == cur;
        bool hv = hover(cx, y, cw, 18.0);
        if (hv && g_click && ui_free() && !sel) { sv(key, static_cast<float64>(i)); g_df_refresh = true; g_click = false; }
        float64 a = anim_to(sid("dfc" + key + opts[i]), sel ? 1.0 : (hv ? 0.35 : 0.0), 18.0);
        rr(cx, y, cw, 18.0, mix(M_FIELD, wa(M_ACC, 0.16), a), 0.0);
        rro(cx, y, cw, 18.0, mix(M_LINE, wa(M_ACC, 0.75), a), 0.0);
        std::string l = opts[i];
        tf(l, cx + (cw - tfw(l, g_f_cap)) * 0.5, y + 2.0, mix(M_MUTED, M_ACC2, a), g_f_cap);
    }
}
float64 df_mini(const std::string& label, float64 x, float64 y, const std::string& key) {
    float64 w = 14.0 + tfw(label, g_f_small);
    bool hv = hover(x - 2.0, y - 2.0, w + 4.0, 16.0);
    if (hv && g_click && ui_free()) { sv(key, S(key) ? 0.0 : 1.0); g_df_refresh = true; g_click = false; }
    float64 t = anim_to(sid("dfm" + key), S(key) ? 1.0 : 0.0, 20.0);
    rr(x, y + 3.0, 8.0, 8.0, M_FIELD2, 0.0);
    rro(x, y + 3.0, 8.0, 8.0, mix(M_BORDER, M_ACC, t), 0.0);
    if (t > 0.02) rr(x + 2.0, y + 5.0, 4.0, 4.0, wa(M_ACC, t), 0.0);
    tf(label, x + 14.0, y, hv ? M_SUB : M_MUTED, g_f_small);
    return w;
}
void df_section(const std::string& title, int64 count, float64 x, float64 y, float64 w) {
    tf(title, x, y, M_MUTED, g_f_cap);
    float64 tx = x + tfw(title, g_f_cap) + 6.0;
    if (count >= 0) { std::string n = std::to_string(count); tf(n, tx, y, M_DIM, g_f_mono_s); tx = tx + tfw(n, g_f_mono_s) + 6.0; }
    rr(tx + 2.0, y + 7.0, x + w - tx - 2.0, 1.0, M_LINE, 0.0);
}
int64 df_card(float64 x, float64 y, float64 w, const std::string& name, const std::string& rank, const std::string& detail,
              const std::string& st, const std::string& b1, int64 k1, const std::string& b2, int64 k2, bool hot, bool can_block,
              const std::string& plat, int64 av) {
    float64 h = 48.0;
    bool hv = hover(x, y, w, h);
    float64 a = anim_to(sid("dfcard" + name + b1), hv ? 1.0 : 0.0, 16.0);
    rr(x, y, w, h, mix(M_CARD, M_FIELD, a * 0.8), 0.0);
    rro(x, y, w, h, mix(M_LINE, M_BORDER, a), 0.0);
    if (hot) acc_bar(x, y, 2.0, h, 0.6 + 0.4 * sin(g_time * 4.0));
    df_avatar(x + 10.0, y + 10.0, 28.0, name, av);
    float64 bh = 22.0;
    float64 bw1 = b1.size() > 0 ? tfw(b1, g_f_semi) + 20.0 : 0.0;
    float64 bw2 = b2.size() > 0 ? tfw(b2, g_f_semi) + 20.0 : 0.0;
    float64 bx = x + w - 10.0;
    int64 hit = 0;
    if (b2.size() > 0) { bx = bx - bw2; if (df_btn(b2, bx, y + 13.0, bw2, bh, k2, name + b2)) hit = 2; bx = bx - 5.0; }
    if (b1.size() > 0) { bx = bx - bw1; if (df_btn(b1, bx, y + 13.0, bw1, bh, k1, name + b1)) hit = 1; bx = bx - 5.0; }
    if (can_block && a > 0.02) {
        float64 xx = bx - 16.0; float64 xy = y + 17.0;
        bool xh = hover(xx - 3.0, xy - 3.0, 16.0, 16.0);
        color xc = wa(xh ? M_WARN : M_DIM, a);
        ln(xx, xy, xx + 9.0, xy + 9.0, ua(xc), 1.4);
        ln(xx + 9.0, xy, xx, xy + 9.0, ua(xc), 1.4);
        int64 xid = sid("dfblk" + name);
        if (xh && g_click && ui_free()) {
            if (g_anim.contains(xid) && g_time - g_anim[xid] < 3.0) { hit = 3; g_anim[xid] = -100.0; }
            else { g_anim[xid] = g_time; g_click = false; }
        }
        bool armed = g_anim.contains(xid) && g_time - g_anim[xid] < 3.0;
        if (armed) tf("block?", xx - tfw("block?", g_f_small) - 4.0, xy - 3.0, M_WARN, g_f_small);
        if (xh) g_tip = "block: you won't see each other again (click twice)";
        bx = bx - 20.0;
    }
    float64 tx = x + 46.0;
    float64 room = bx - tx - 4.0;
    tf(df_fit(name, room, g_f_semi), tx, y + 7.0, M_TEXT, g_f_semi);
    float64 lx = tx;
    if (rank.size() > 0 && df_pill_w(rank) < room) { df_pill(rank, lx, y + 26.0, df_rank_col(rank)); lx = lx + df_pill_w(rank) + 4.0; }
    if (plat.size() > 0 && lx + df_pill_w(plat) - tx < room) { df_pill(plat, lx, y + 26.0, df_plat_col(plat)); lx = lx + df_pill_w(plat) + 6.0; }
    std::string d = df_fit(detail, bx - lx - 4.0 - (st.size() > 0 ? 60.0 : 0.0), g_f_small);
    tf(d, lx, y + 26.0, M_MUTED, g_f_small);
    lx = lx + tfw(d, g_f_small) + 8.0;
    if (st.size() > 0 && lx + 50.0 < bx) {
        fcirc(lx + 2.5, y + 34.0, 2.5, ua(df_state_col(st)));
        tf(df_where(st), lx + 9.0, y + 26.0, M_DIM, g_f_small);
    }
    if (hit > 0) g_click = false;
    return hit;
}

void df_handle(float64 hx, float64 hy, float64 hw, float64 hh, bool right) {
    bool open = S("df_panel");
    bool hv = hover_raw(hx, hy, hw, hh);
    if (hv && g_click && ui_free()) { sv("df_panel", open ? 0.0 : 1.0); g_click = false; }
    float64 ha = anim_to(940002, hv ? 1.0 : 0.0, 20.0);
    rr(hx, hy, hw, hh, mix(M_RAIL, M_FIELD, ha), 0.0);
    rro(hx - 1.0, hy - 1.0, hw + 2.0, hh + 2.0, color(0, 0, 0, 255), 0.0);
    rro(hx, hy, hw, hh, mix(M_BORDER, wa(M_ACC, 0.8), open ? 1.0 : ha * 0.6), 0.0);
    acc_bar(right ? hx + hw - 2.0 : hx, hy + 1.0, 2.0, hh - 2.0, open ? 1.0 : 0.3 + 0.4 * ha);
    df_people(hx + hw * 0.5 + 1.0, hy + 20.0, 15.0, open ? M_ACC : mix(M_MUTED, M_TEXT, ha));
    float64 cx = hx + hw * 0.5; float64 cy = hy + hh * 0.5 + 2.0;
    float64 d = (right != open) ? 1.0 : -1.0;
    color cc = ua(mix(M_DIM, M_SUB, ha));
    ln(cx - 2.0 * d, cy - 4.0, cx + 2.0 * d, cy, cc, 1.3);
    ln(cx + 2.0 * d, cy, cx - 2.0 * d, cy + 4.0, cc, 1.3);
    g_df_m.lock(); int64 ninv = g_df_inv.size(); int64 nm = g_df_match.size(); int64 nu = g_df_users.size(); g_df_m.unlock();
    float64 by = hy + hh - 16.0;
    if (!S("df_on")) { fcirc(cx, by + 4.0, 2.5, ua(M_DIM)); }
    else if (ninv > 0) {
        float64 p = 0.75 + 0.25 * sin(g_time * 5.0);
        std::string n = std::to_string(ninv);
        float64 bw = max(14.0, tfw(n, g_f_cap) + 6.0);
        rr(cx - bw * 0.5, by - 3.0, bw, 14.0, wa(M_ACC, p), 0.0);
        tf(n, cx - tfw(n, g_f_cap) * 0.5, by - 2.5, color(12, 12, 15, 255), g_f_cap);
    } else {
        std::string n = nu > 0 ? std::to_string(nu) : "";
        fcirc(cx, by + 4.0, 2.5, ua(nm > 0 ? M_ACC : M_OK));
        if (n.size() > 0) tf(n, cx - tfw(n, g_f_cap) * 0.5, by - 12.0, M_MUTED, g_f_cap);
    }
    if (hv) g_tip = open ? "close the duo finder" : "duo finder: Odyssey players looking for a duo";
}

void df_link_icon(float64 cx, float64 cy, color c) {
    rro(cx - 13.0, cy - 7.0, 16.0, 10.0, c, 5.0);
    rro(cx - 3.0, cy - 3.0, 16.0, 10.0, c, 5.0);
}
void df_link_body(float64 x0, float64 y, float64 w0, float64 bottom, float64 cx) {
    bool on = S("duo_on");
    float64 ch = 104.0;
    rr(x0, y, w0, ch, M_CARD, 0.0);
    rro(x0, y, w0, ch, M_LINE, 0.0);
    std::vector<color> fg = {wa(M_ACC, 0.10), wa(M_ACC, 0.0)};
    grad(x0 + 1.0, y + 1.0, w0 - 2.0, 44.0, fg, false);
    rr(x0 + 12.0, y + 11.0, 34.0, 34.0, wa(M_ACC, 0.12), 0.0);
    rro(x0 + 12.0, y + 11.0, 34.0, 34.0, wa(M_ACC, 0.5), 0.0);
    df_link_icon(x0 + 29.0, y + 28.0, on ? M_ACC : M_MUTED);
    tf("odyssey duo link", x0 + 56.0, y + 11.0, M_TEXT, g_f_semi);
    tf("for teammates already in your match", x0 + 56.0, y + 28.0, M_DIM, g_f_small);
    float64 ry = y + 56.0;
    tf("link with odyssey teammates", x0 + 12.0, ry, on ? M_SUB : M_MUTED, g_f_body);
    df_switch(x0 + w0 - 12.0 - 30.0, ry + 2.0, "duo_on");
    df_mini("celebrate goals together (both autopilots on)", x0 + 12.0, ry + 26.0, "duo_celebrate");
    y = y + ch + 14.0;

    df_section("what it does", -1, x0, y, w0); y = y + 20.0;
    std::vector<std::string> what = {"teammates who also run odyssey get a badge over their car",
                                     "both autopilots on: they high five after your goals",
                                     "links by itself in a match, no invite or name needed"};
    for (int64 i = 0; i < what.size(); i++) {
        rr(x0 + 2.0, y + 6.0, 4.0, 4.0, wa(M_ACC, on ? 0.9 : 0.4), 0.0);
        tf(df_fit(what[i], w0 - 14.0, g_f_small), x0 + 12.0, y, on ? M_MUTED : M_DIM, g_f_small);
        y = y + 17.0;
    }
    y = y + 10.0;

    g_duo_m.lock();
    std::vector<std::string> names = g_duo_mate_name;
    std::vector<int64> state;
    for (int64 i = 0; i < g_duo_mate_key.size(); i++) {
        std::string k = g_duo_mate_key[i];
        if (!g_duo_linked.contains(k)) state.push_back(-1);
        else state.push_back(g_duo_linked[k]);
    }
    std::string ds = g_duo_status;
    g_duo_m.unlock();
    bool inm = valid_ptr(g_ge) && valid_ptr(g_car);
    df_section("this match", inm && on ? names.size() : -1, x0, y, w0); y = y + 20.0;
    if (!on || !inm || names.size() == 0) {
        float64 ey = y + 22.0;
        df_link_icon(cx + DF_DW * 0.5 + 2.0, ey, M_LINE);
        std::string a = !on ? "link is off" : (!inm ? "not in a match" : "no human teammates");
        std::string b = !on ? "turn it on to spot odyssey teammates" : (!inm ? "join a match with a friend who runs odyssey" : "bots and solo queues have nobody to link");
        tf(a, cx + (DF_DW - tfw(a, g_f_semi)) * 0.5, ey + 16.0, M_MUTED, g_f_semi);
        tf(b, cx + (DF_DW - tfw(b, g_f_small)) * 0.5, ey + 33.0, M_DIM, g_f_small);
    } else {
        for (int64 i = 0; i < names.size() && y < bottom - 50.0; i++) {
            std::string d = "no odyssey detected";
            std::string b = "";
            if (state[i] >= 0) { d = state[i] == 1 ? "odyssey  |  autopilot on" : "odyssey  |  autopilot off"; b = "linked"; }
            df_card(x0, y, w0, names[i], "", d, "", b, 4, "", 1, false, false, "", 0);
            y = y + 54.0;
        }
    }
    if (on && (ds.find("can't") >= 0 || ds.find("said") >= 0)) tf(df_fit(ds, w0, g_f_small), x0, bottom - 22.0, M_WARN, g_f_small);
}

void df_drawer(float64 wx, float64 wy, float64 W, float64 H) {
    bool right = wx + W + DF_DW + 26.0 <= SW;
    float64 t = anim_to(940001, S("df_panel") ? 1.0 : 0.0, 13.0);
    float64 e = t * t * (3.0 - 2.0 * t);
    float64 dw = DF_DW * e;
    float64 hw = 22.0; float64 hh = 92.0;
    df_handle(right ? wx + W + dw : wx - dw - hw, wy + 56.0, hw, hh, right);
    if (e < 0.01) return;
    g_df_ui_t = get_tickcount64();
    float64 px = right ? wx + W : wx - dw;
    rr(px, wy, dw, H, M_BG, 0.0);
    rro(px - 1.0, wy - 1.0, dw + 2.0, H + 2.0, color(0, 0, 0, 255), 0.0);
    rro(px, wy, dw, H, M_BORDER, 0.0);
    top_line(right ? wx + 1.0 : px + 1.0, wy + 1.0, W + dw - 2.0, 2.0, 1.0);
    clip(px + 1.0, wy + 3.0, dw - 2.0, H - 4.0);
    float64 sa = g_ui_a;
    g_ui_a = g_ui_a * e;
    float64 cx = right ? px + dw - DF_DW : px;
    float64 x0 = cx + 14.0; float64 w0 = DF_DW - 28.0;

    g_df_m.lock();
    std::vector<DfUser> us = g_df_users; std::vector<DfUser> inv = g_df_inv;
    std::vector<DfSent> sent = g_df_sent; std::vector<DfMatch> ms = g_df_match;
    std::string epic = g_df_epic; std::string rank = g_df_rank; std::string status = g_df_status; std::string shown = g_df_shown;
    g_df_m.unlock();
    bool on = S("df_on");
    bool live = on && g_df_online;

    int64 tab = static_cast<int64>(gv("df_tab")); if (tab < 0 || tab > 1) tab = 0;
    tf("duo", x0, wy + 11.0, M_TEXT, g_f_head);
    std::string st = live ? std::format("{} looking", us.size()) : (on ? "connecting" : "hidden");
    color stc = live ? M_OK : (on ? M_WARN : M_DIM);
    if (tab == 1) {
        bool lon = S("duo_on");
        st = !lon ? "link off" : (g_duo_ready ? "linked" : "link on");
        stc = !lon ? M_DIM : (g_duo_ready ? M_OK : M_ACC);
    }
    tf(st, x0 + w0 - tfw(st, g_f_semi), wy + 14.0, live || (tab == 1 && g_duo_ready) ? M_SUB : M_DIM, g_f_semi);
    rr(px + 1.0, wy + HEAD_H, dw - 2.0, 1.0, M_LINE, 0.0);
    std::vector<std::string> tl = {"find a duo", "in match"};
    float64 tw2 = w0 * 0.5;
    float64 ta = anim_to(940010, static_cast<float64>(tab), 16.0);
    for (int64 i = 0; i < 2; i++) {
        float64 tx = x0 + tw2 * static_cast<float64>(i);
        bool hv = hover(tx, wy + HEAD_H + 1.0, tw2, 30.0);
        if (hv && g_click && ui_free() && i != tab) { sv("df_tab", static_cast<float64>(i)); tab = i; g_click = false; }
        float64 s1 = 1.0 - clamp(abs(ta - static_cast<float64>(i)), 0.0, 1.0);
        tf(tl[i], tx + (tw2 - tfw(tl[i], g_f_semi)) * 0.5, wy + HEAD_H + 8.0, mix(hv ? M_SUB : M_MUTED, M_TEXT, s1), g_f_semi);
    }
    acc_bar(x0 + ta * tw2 + 24.0, wy + HEAD_H + 29.0, tw2 - 48.0, 2.0, 1.0);
    rr(px + 1.0, wy + HEAD_H + 31.0, dw - 2.0, 1.0, M_LINE, 0.0);
    std::string sub = tab == 0 ? "odyssey players looking for someone to queue with" : "spots teammates in your match who also run odyssey";
    tf(sub, cx + (DF_DW - tfw(sub, g_f_small)) * 0.5, wy + HEAD_H + 38.0, M_DIM, g_f_small);
    float64 bottom = wy + H - FOOT_H;
    float64 y = wy + HEAD_H + 60.0;
    if (tab == 1) df_link_body(x0, y, w0, bottom, cx);
    else {

    float64 ch = 150.0;
    rr(x0, y, w0, ch, M_CARD, 0.0);
    rro(x0, y, w0, ch, M_LINE, 0.0);
    std::vector<color> fg = {wa(M_ACC, 0.10), wa(M_ACC, 0.0)};
    grad(x0 + 1.0, y + 1.0, w0 - 2.0, 44.0, fg, false);
    std::string me = shown.size() > 0 ? shown : "you";
    df_avatar(x0 + 12.0, y + 11.0, 34.0, me, g_df_av_me);
    std::string rk = rank.size() > 0 ? rank : "unranked";
    float64 rw = df_pill_w(rk);
    tf(df_fit(me, w0 - 70.0 - rw, g_f_semi), x0 + 56.0, y + 11.0, M_TEXT, g_f_semi);
    std::string pl = g_df_plat;
    std::string acc = "no account yet | join free play";
    color ac = M_WARN;
    if (pl == "epic") { acc = "epic | shares epic name"; ac = df_plat_col(pl); }
    else if (pl == "steam") { acc = "steam | shares steam link"; ac = df_plat_col(pl); }
    else if (pl == "console") { acc = "console | epic duos add you"; ac = df_plat_col(pl); }
    fcirc(x0 + 58.0, y + 36.0, 2.0, ua(ac));
    tf(df_fit(acc, w0 - 78.0, g_f_small), x0 + 64.0, y + 28.0, pl.size() > 0 ? M_DIM : wmul(M_WARN, 0.85), g_f_small);
    df_pill(rk, x0 + w0 - 12.0 - rw, y + 12.0, df_rank_col(rk));
    float64 ry = y + 56.0;
    tf("visible to other players", x0 + 12.0, ry, on ? M_SUB : M_MUTED, g_f_body);
    df_switch(x0 + w0 - 12.0 - 30.0, ry + 2.0, "df_on");
    tf("region", x0 + 12.0, ry + 26.0, M_DIM, g_f_cap);
    df_chips(x0 + 60.0, ry + 23.0, w0 - 72.0, DF_REGIONS, "df_region");
    tf("playlist", x0 + 12.0, ry + 50.0, M_DIM, g_f_cap);
    df_chips(x0 + 60.0, ry + 47.0, w0 - 72.0, DF_PLS, "df_pl");
    float64 mx = x0 + 12.0;
    mx = mx + df_mini("show my perception name", mx, ry + 74.0, "df_name") + 14.0;
    df_mini("pop-up on invites", mx, ry + 74.0, "df_toast");
    y = y + ch + 12.0;

    if (status.size() > 0 && (status.find("can't") >= 0 || status.find(": ") >= 0) && on) {
        rr(x0, y, w0, 22.0, wa(M_WARN, 0.08), 0.0);
        rr(x0, y, 2.0, 22.0, M_WARN, 0.0);
        tf(df_fit(status, w0 - 16.0, g_f_small), x0 + 10.0, y + 3.0, M_WARN, g_f_small);
        y = y + 30.0;
    }

    if (!on) {
        float64 my = y + (bottom - y) * 0.5 - 50.0;
        df_people(cx + DF_DW * 0.5, my, 34.0, M_DIM);
        std::string a = "you're hidden";
        tf(a, cx + (DF_DW - tfw(a, g_f_semi)) * 0.5, my + 30.0, M_SUB, g_f_semi);
        std::string b = "go online to see who's looking and get invites";
        tf(b, cx + (DF_DW - tfw(b, g_f_small)) * 0.5, my + 48.0, M_DIM, g_f_small);
        if (df_btn("go online", cx + DF_DW * 0.5 - 55.0, my + 72.0, 110.0, 26.0, 0, "goonline")) { sv("df_on", 1.0); g_click = false; }
    } else {
        float64 ly = y; float64 lh = bottom - 8.0 - ly;
        if (hover_raw(x0, ly, w0, lh) && g_wheel != 0.0) {
            float64 notches = g_wheel;
            if (abs(notches) > 6.0) notches = notches / 120.0;
            g_df_scroll = g_df_scroll - clamp(notches, -3.0, 3.0) * 50.0;
            g_wheel = 0.0;
        }
        clip(x0 - 4.0, ly, w0 + 8.0, lh);
        bool svp = g_vp_on; float64 s1 = g_vp_x; float64 s2 = g_vp_y; float64 s3 = g_vp_w; float64 s4 = g_vp_h;
        g_vp_on = true; g_vp_x = x0 - 4.0; g_vp_y = ly; g_vp_w = w0 + 8.0; g_vp_h = lh;
        float64 cy = ly - g_df_scroll_a;
        float64 c0 = cy;
        if (inv.size() > 0) {
            df_section("invites", inv.size(), x0, cy, w0); cy = cy + 20.0;
            for (int64 i = 0; i < inv.size(); i++) {
                int64 h = df_card(x0, cy, w0, inv[i].name, inv[i].rank, inv[i].region + "  " + inv[i].pl, "", "accept", 0, "no", 1, true, true, inv[i].plat, inv[i].av);
                if (h == 1) df_queue("respond|" + inv[i].pub + "|1");
                if (h == 2) df_queue("respond|" + inv[i].pub + "|0");
                if (h == 3) df_queue("block|" + inv[i].pub);
                cy = cy + 54.0;
            }
            cy = cy + 8.0;
        }
        if (ms.size() > 0) {
            df_section("your duos", ms.size(), x0, cy, w0); cy = cy + 20.0;
            for (int64 i = 0; i < ms.size(); i++) {
                int64 mode = df_add_mode(ms[i]);
                bool duo_on = false;
                for (int64 k = 0; k < us.size(); k++) if (us[k].pub == ms[i].pub && ms[i].pub.size() > 0) duo_on = true;
                std::string d = "no shared platform, link epic in rocket league";
                std::string b = "";
                if (mode == 0) { d = "epic: " + ms[i].epic; b = "copy"; }
                else if (mode == 1) { d = "steam friend"; b = "copy link"; }
                else if (mode == 2) d = "they add you, accept their request";
                d = (duo_on ? "online | " : "offline | ") + d;
                int64 h = df_card(x0, cy, w0, ms[i].name, "", d, "", b, 3, "", 1, false, false, ms[i].plat, ms[i].av);
                if (h == 1 && mode == 0) toast(copy_to_clipboard(ms[i].epic) ? "copied " + ms[i].epic + "  |  rocket league > friends > add friend" : "clipboard refused, the name is " + ms[i].epic);
                if (h == 1 && mode == 1) {
                    std::string url = "https://steamcommunity.com/profiles/" + ms[i].sid;
                    toast(copy_to_clipboard(url) ? "steam link copied  |  open it and hit add friend" : "clipboard refused: " + url);
                }
                cy = cy + 54.0;
            }
            cy = cy + 8.0;
        }
        df_section("looking now", us.size(), x0, cy, w0); cy = cy + 20.0;
        if (us.size() == 0) {
            float64 ey = cy + 26.0;
            df_people(cx + DF_DW * 0.5, ey, 26.0, M_LINE);
            std::string a = live ? "nobody's looking right now" : "connecting...";
            tf(a, cx + (DF_DW - tfw(a, g_f_semi)) * 0.5, ey + 24.0, M_MUTED, g_f_semi);
            std::string b = "you're listed, invites show up here";
            if (live) tf(b, cx + (DF_DW - tfw(b, g_f_small)) * 0.5, ey + 41.0, M_DIM, g_f_small);
            cy = cy + 110.0;
        } else {
            int64 ri = static_cast<int64>(gv("df_region")); if (ri < 0 || ri >= DF_REGIONS.size()) ri = 0;
            for (int64 pass = 0; pass < 2; pass++) {
                for (int64 i = 0; i < us.size(); i++) {
                    if ((us[i].region == DF_REGIONS[ri]) != (pass == 0)) continue;
                    std::string state = "";
                    for (int64 k = 0; k < sent.size(); k++) if (sent[k].pub == us[i].pub) state = sent[k].state;
                    std::string b = "invite"; int64 k = 0;
                    if (state == "pending") { b = "sent"; k = 2; }
                    else if (state == "accepted") { b = "duo"; k = 3; }
                    int64 h = df_card(x0, cy, w0, us[i].name, us[i].rank, us[i].region + "  " + us[i].pl, us[i].st, b, k, "", 1, false, true, us[i].plat, us[i].av);
                    if (h == 1 && k == 0) df_queue("invite|" + us[i].pub);
                    if (h == 3) df_queue("block|" + us[i].pub);
                    cy = cy + 54.0;
                }
            }
        }
        float64 content = cy - c0;
        float64 maxs = max(0.0, content - lh);
        g_df_scroll = clamp(g_df_scroll, 0.0, maxs);
        g_df_scroll_a = clamp(g_df_scroll_a + (g_df_scroll - g_df_scroll_a) * (1.0 - exp(-18.0 * g_dt)), 0.0, maxs);
        g_vp_on = svp; g_vp_x = s1; g_vp_y = s2; g_vp_w = s3; g_vp_h = s4;
        clip_pop();
        if (maxs > 0.0) {
            float64 sh = max(24.0, lh * lh / (content + 1.0));
            rr(x0 + w0 + 6.0, ly + (lh - sh) * (g_df_scroll_a / maxs), 2.0, sh, uaa(M_ACC, 0.7), 0.0);
            if (g_df_scroll_a < maxs - 2.0) {
                std::vector<color> fd = {color(10, 10, 13, 0), uaa(M_BG, 1.0)};
                grad(x0 - 4.0, ly + lh - 20.0, w0 + 8.0, 20.0, fd, false);
            }
        }
    }

    }

    rr(px + 1.0, bottom, dw - 2.0, 1.0, M_LINE, 0.0);
    if (on && tab == 0) {
        std::string ub = "reset blocked";
        float64 uw = tfw(ub, g_f_small);
        float64 ux = x0 + w0 - uw; float64 uy = bottom - 16.0;
        bool uh = hover(ux - 3.0, uy - 2.0, uw + 6.0, 16.0);
        tf(ub, ux, uy, uh ? M_SUB : M_DIM, g_f_small);
        if (uh && g_click && ui_free()) { df_queue("unblock"); toast("blocked list cleared"); g_click = false; }
        if (uh) g_tip = "show everyone you blocked again";
    }
    std::string fl = ""; std::string fr = ""; color fc = M_DIM;
    if (tab == 0) {
        int64 ri = static_cast<int64>(gv("df_region")); if (ri < 0 || ri >= DF_REGIONS.size()) ri = 0;
        int64 pi = static_cast<int64>(gv("df_pl")); if (pi < 0 || pi >= DF_PLS.size()) pi = 1;
        fl = live ? "listed" : (on ? "connecting" : "hidden");
        fl = fl + "  |  " + lower_s(DF_REGIONS[ri]) + " " + DF_PLS[pi];
        fc = live ? M_OK : (on ? M_WARN : M_DIM);
        if (live) fr = std::format("synced {}s", (get_tickcount64() - g_df_sent_t) / 1000);
    } else {
        int64 nl = 0;
        g_duo_m.lock(); for (int64 i = 0; i < g_duo_mate_key.size(); i++) if (g_duo_linked.contains(g_duo_mate_key[i])) nl++; g_duo_m.unlock();
        bool inm = valid_ptr(g_ge) && valid_ptr(g_car);
        fl = !S("duo_on") ? "off" : (inm ? std::format("in match  |  {} linked", nl) : "waiting for a match");
        fc = !S("duo_on") ? M_DIM : (nl > 0 ? M_OK : M_ACC);
    }
    fcirc(x0 + 3.0, bottom + 12.0, 2.5, ua(fc));
    tf(fl, x0 + 12.0, bottom + 5.0, M_MUTED, g_f_mono_s);
    if (fr.size() > 0) tf(fr, x0 + w0 - tfw(fr, g_f_mono_s), bottom + 5.0, M_DIM, g_f_mono_s);
    g_ui_a = sa;
    clip_pop();
}

int64 g_mx_tab = 0;
void page_settings(int64 sub) {
    begin_card("Keys", 0);
    ui_key("Menu", "k_menu", "");
    ui_key("Panic (hide overlay)", "k_panic", "");
    end_card();
    begin_card("Config", 0);
    float64 bw = (g_cw - 8.0) * 0.5;
    if (ui_button("Load", g_cx, bw, false)) { cfg_load(); toast(g_cfg_msg); }
    if (ui_button("Save", g_cx + bw + 8.0, bw, true)) { cfg_save(); toast(g_cfg_msg); }
    g_cy = g_cy + 38.0;
    ui_note("File: " + CFG_FILE, M_DIM);
    end_card();
    begin_card("Status", 1);
    ui_kv("Game", g_attached ? "attached" : "waiting", g_attached ? M_OK : M_WARN);
    if (g_attached) ui_kv("PID", std::to_string(g_pid), M_SUB);
    ui_kv("Match", valid_ptr(g_ge) ? "in match" : "menu", valid_ptr(g_ge) ? M_OK : M_MUTED);
    ui_kv("Cars", std::to_string(g_cars.size()), M_SUB);
    ui_kv("Boost pads", std::to_string(g_pads.size()), M_SUB);
    ui_kv("Draw time", std::format("{:.2f} ms", g_draw_ms), M_SUB);
    if (dbg_err.size() > 0) ui_note(dbg_err, M_WARN);
    end_card();
    begin_card("Menu", 0);
    ui_color("Accent", "ui_acc");
    ui_check("Rainbow line", "ui_rainbow", "");
    ui_check("Watermark", "wm_on", "");
    ui_check("Keybind list", "kb_on", "Shows every enabled bot with its key and live state. Drag it by its title while the menu is open.");
    std::vector<std::string> so = {"auto", "100%", "125%", "150%", "175%"};
    std::vector<float64> sv_ = {-1.0, 1.0, 1.25, 1.5, 1.75};
    int64 si = 0;
    for (int64 i = 1; i < sv_.size(); i++) if (abs(gv("ui_scale") - sv_[i]) < 0.01) si = i;
    int64 ns = ui_seg(std::format("UI size  ({:.0f}%)", g_us * 100.0), "ui_scale_seg", so, si);
    if (ns != si) sv("ui_scale", sv_[ns]);
    end_card();
    begin_card("Debug", 1);
    ui_check("Debug overlay", "dbg", "Raw values: pointers, pad flags, car state.");
    end_card();
    begin_card("Misc", 1);
    std::vector<std::string> mtabs = {"Menus", "Match", "Camera", "Free play", "Discord"};
    if (g_mx_tab > 4) g_mx_tab = 0;
    g_mx_tab = ui_seg("", "mx_tabs", mtabs, g_mx_tab);
    if (g_mx_tab == 1) {
        ui_check("Auto skip replays", "mx_skip", "Holds your \"skip replay\" vote on every tick of every goal replay — Odyssey writes it directly, no keybind needed. The replay still ends once everyone in the match has voted (bots always have); in 2s/3s an opponent without auto-skip will ride it out.");
        if (S("mx_skip") && g_as_status.size() > 0) ui_note(g_as_status, g_as_status.find("on") == 0 ? M_ACC : (g_as_status.find("exception") >= 0 || g_as_status.find("not found") >= 0 ? M_WARN : M_DIM));
        if (ui_check("Auto clips (OBS)", "cl_on", "Saves a clip of your highlights through OBS's Replay Buffer: flip reset, ceiling, bicycle and aerial goals, 130+ km/h rockets, overtime and last-second winners, epic saves. The clip shows only the game, never Odyssey.")) {
            ind_begin();
            ui_check("Every goal", "cl_all", "Also clip normal goals.");
            ui_check("Saves", "cl_saves", "");
            ui_check("Demos", "cl_demos", "");
            ui_check("Post my highlights to Discord", "cl_post", "Uploads the clip of special plays with your Perception name and the score to the Odyssey Discord. Staff approve it before it shows in #highlights. Off unless you turn it on.");
            if (ui_button("Link OBS", g_cx, 120.0, false)) { g_cl_link_at = get_tickcount64() + 3000; clip_say("click OBS's Save Replay hotkey box now, Odyssey presses the key in 3 s", false); }
            g_cy = g_cy + 32.0;
            ui_note("OBS: Settings > Output > Replay Buffer on, Recording Path = the clips folder next to odyssey.em. Settings > Hotkeys > Save Replay: click the box, then Link OBS. Start the Replay Buffer before playing.", M_DIM);
            g_cl_m.lock(); std::string cs = g_cl_status; g_cl_m.unlock();
            if (cs.size() > 0) ui_note(cs, cs.find("not posted") == 0 || cs.find("exception") >= 0 ? M_WARN : M_DIM);
            ind_end();
        }
    } else if (g_mx_tab == 0) {
        ui_check("Psyonix dev tab", "mx_dev", "Unlocks the hidden DEV tab in Rocket League's own Settings menu. Psyonix ships it switched off.");
        ui_check("Veggie rank icons", "mx_veg", "Rocket League's April Fools rank icons on the competitive playlists.");
        ui_check("Odyssey stage", "stage_on", "Odyssey's own backdrop on the main menu: a dark band and the wordmark.");
        ui_check("Pigeon playlist art", "mx_pig", "Rocket League's April Fools art on the playlist cards.");
        if (g_mx_status.size() > 0) ui_note(g_mx_status, g_mx_status.find("active") >= 0 ? M_ACC : M_WARN);
    } else if (g_mx_tab == 2) {
        if (ui_check("Uncapped camera", "mc_on", "Pushes Rocket League's own camera past the settings limits (FOV caps at 110 in game).")) {
            ind_begin();
            ui_slider("Field of view", "mc_fov", 60.0, 170.0, 1.0, "", "");
            ui_slider("Distance", "mc_dist", 100.0, 1500.0, 10.0, "", "");
            ui_slider("Height", "mc_height", 40.0, 800.0, 10.0, "", "");
            ui_slider("Angle", "mc_angle", -45.0, 20.0, 1.0, "", "");
            ind_end();
        }
    } else if (g_mx_tab == 4) {
        ui_check("Share my live match", "live_on", "Shows your current match in the Odyssey Discord (#live-matches). Sends your Perception name, playlist, score, time left, rank and MMR, match stats, each team's average MMR (no names) and how much of the match the autopilot played. Nothing else. Off unless you turn it on.");
        if (S("live_on") && g_live_status.size() > 0) ui_note(g_live_status, g_live_status.find("can't") >= 0 || g_live_status.find("said") >= 0 ? M_WARN : M_DIM);
    } else {
        if (ui_check("Game speed", "fp_speed", "Real slow motion (or fast forward) for the whole game in free play.")) {
            ind_begin();
            ui_slider("Speed", "fp_speed_v", 0.05, 2.0, 0.05, "x", "");
            ui_key("Only while held", "fp_speed_key", "Leave unbound to keep it on all the time.");
            ind_end();
        }
        if (ui_check("Ball gravity", "fp_bgrav", "Moon ball, zero-g ball or a ball that falls up. 1 = normal.")) { ind_begin(); ui_slider("Gravity", "fp_bgrav_v", -1.0, 3.0, 0.05, "x", ""); ind_end(); }
        if (ui_check("Car gravity", "fp_cgrav", "Floaty jumps and long aerials for your car. 1 = normal.")) { ind_begin(); ui_slider("Gravity", "fp_cgrav_v", -1.0, 3.0, 0.05, "x", ""); ind_end(); }
        if (ui_check("Freeze the world", "fp_freeze", "Press the key to freeze the ball mid-air, press again to let it go.")) { ind_begin(); ui_key("Freeze key", "fp_freeze_key", ""); ind_end(); }
        if (g_fp_status.size() > 0) ui_note(g_fp_status, g_fp_status.find("exception") >= 0 ? M_WARN : M_DIM);
    }
    end_card();
}

bool ui_pick_row(const std::string& title, const std::string& sub, bool selected, bool loaded) {
    float64 x = g_cx; float64 y = g_cy; float64 w = g_cw; float64 h = sub.size() > 0 ? 36.0 : 26.0;
    bool hv = hover(x, y, w, h);
    float64 hh = anim_to(sid("row" + title) + 1, hv ? 1.0 : 0.0, 20.0);
    rr(x, y, w, h, selected ? M_FIELD2 : mix(M_FIELD, M_FIELD2, hh * 0.7), 0.0);
    rro(x - 1.0, y - 1.0, w + 2.0, h + 2.0, color(0, 0, 0, 255), 0.0);
    if (selected) acc_bar(x, y, 2.0, h, 1.0);
    tf(title, x + 10.0, y + (sub.size() > 0 ? 3.0 : 6.0), selected ? M_ACC : mix(M_SUB, M_TEXT, hh), g_f_semi);
    if (sub.size() > 0) tf(lower_s(sub), x + 10.0, y + 19.0, M_MUTED, g_f_small);
    if (loaded) { std::string p = "loaded"; tf(p, x + w - 8.0 - tfw(p, g_f_mono_s), y + 4.0, M_ACC, g_f_mono_s); }
    g_cy = g_cy + h + 6.0;
    return hv && g_click && ui_free();
}

void page_autopilot(int64 sub) {
    begin_card("Autopilot", 0);
    if (ui_check("Enable", "nn_on", "A trained PPO bot (indonesian_coconut) drives the car: same inputs a real player has, 15 decisions per second.")) {
        ind_begin();
        ui_key("Key", "nn_key", "");
        std::vector<std::string> mo = {"Hold", "Toggle"};
        int64 m = ui_seg("", "nn_mode", mo, gb("nn_toggle") ? 1 : 0);
        sv("nn_toggle", m == 1 ? 1.0 : 0.0);
        ui_note("Holding any other bot key takes over while it is held (manual aerial, demo, flips).", M_DIM);
        ind_end();
    }
    end_card();
    begin_card("Live", 0);
    bool on = g_bot_active && g_last_kind == 40;
    ui_kv("State", on ? "driving" : (S("nn_toggle") && g_nn_toggled ? "armed" : "off"), on ? M_OK : M_MUTED);
    ui_kv("Brain", g_nn_ready ? "Odyssey_Model" : "-", g_nn_ready ? M_TEXT : M_WARN);
    ui_kv("Decision", g_nn_ready ? std::format("{:.1f} ms  #{}", g_nn_ms, g_nn_action) : "-", M_SUB);
    ui_kv("Decisions", std::to_string(g_nn_decisions), M_SUB);
    if (S("nn_hold") && g_nn_roll_state.size() > 0) ui_kv("Air roll", g_nn_roll_state, M_SUB);
    ui_kv("Clock", g_nn_clock_src == 1 ? "game physics frame (120 Hz)" : "wall clock (fallback)", g_nn_clock_src == 1 ? M_OK : M_WARN);
    float64 pg = ping_ms();
    int64 pf = phys_frame(); int64 rf = rep_frame();
    std::string net = pg < 0.0 ? "offline" : std::format("{:.0f} ms ping", pg);
    if (pg >= 0.0 && rf > 0 && pf > 0) net = net + std::format("  |  client {} ticks ahead", pf - rf);
    ui_kv("Network", net, M_SUB);
    if (g_nn_opp.size() > 0) ui_note("Sees: " + g_nn_opp, M_DIM);
    if (S("nn_sfko") && g_ko_last.size() > 0) ui_kv("Kickoff", g_ko_last, M_SUB);
    end_card();
    begin_card("Brains", 1);
    if (g_bf_status.size() > 0) ui_note(g_bf_status, g_bf_status.find("failed") >= 0 ? M_WARN : M_DIM);
    else if (g_nn_list.size() == 0) ui_note("No brains found in rl/brains. Convert a checkpoint with tools/bpk2brain.py.", M_WARN);
    ui_kv("Model", "Odyssey_Model", g_nn_ready ? M_OK : M_MUTED);
    if (g_tm_dev) {
        ui_check("Mix models", "nn_mix", "Kickoffs always use the kickoff model. Off: first model drives the rest. On: second model and wall dashes join in.");
    }
    if (g_nn_status.find("ready") < 0 && g_nn_status.find("loading") < 0) ui_note(g_nn_status, M_WARN);
    if (ui_button("Rescan folder", g_cx, g_cw, false)) { g_nn_failed = ""; nn_scan_brains(); toast(std::format("{} brains found", g_nn_list.size())); }
    g_cy = g_cy + 38.0;
    end_card();
    begin_card("Advanced", 1);
    std::vector<std::string> gh = {"Ghost in corner", "Ghost in net"};
    int64 gi = ui_seg("No opponent (freeplay)", "nn_ghost_seg", gh, gb("nn_ghost") ? 0 : 1);
    sv("nn_ghost", gi == 0 ? 1.0 : 0.0);
    ui_check("Goal celebrations", "nn_cele", "After your team scores, the autopilot drives off and does random tricks like a player would; after a goal against it just coasts. Back to normal for the kickoff.");
    ui_check("Steady steering", "nn_steady", "Stops the left-right jiggle while driving. Only acts on the ground, away from the ball, when the bot is flicking the wheel back and forth; the car then gets the average of those inputs. Touches, jumps, drifts and aerials are untouched.");
    ui_check("Mirror X", "nn_mirror", "Debug only: flips the field left / right in what the bot sees.");
    if (ui_check("Humanizer", "hm_on", "Makes the autopilot look like a person to spectators and in replays. It never changes how the car drives, and it does nothing during a kickoff.")) {
        ind_begin();
        ui_check("Ball cam like a player", "hm_cam", "Turns ball cam off while the bot carries the ball on its roof or up a wall and back on afterwards, with a human reaction delay. Automatic, no key bind needed.");
        ui_check("Quick chat", "hm_chat", "Sometimes says Nice shot!, Thanks! or What a save! after a goal or a save, a second or two later like a player would. Uses the default quick chat keys 1 to 4.");
        ui_slider("How often", "hm_chat_pct", 5.0, 80.0, 5.0, " %", "Chance that it says something after a teammate scores or saves. Lower for opponents.");
        ui_check("gg after the match", "hm_gg", "");
        if (g_hm_status.size() > 0) ui_note(g_hm_status, M_DIM);
        ui_note(std::format("ball cam switches {}  |  chats {}", g_hm_cam_toggles, g_hm_chats), M_DIM);
        ind_end();
    }
    if (ui_check("Botsync teammate (splitscreen P2)", "bs_on", "Your splitscreen Player 2 becomes a full bot teammate: the same OD_Plus brain as autopilot, plus a team coordinator that reads the ball's path and everyone's time to it. P2 takes kickoffs or cheats up for the 50/50, attacks when it's first to the ball, saves when the ball is heading in, flies up to finish balls you pop into the air, holds the second-man spot behind your plays (far side, ready for the rebound or centre), covers back post when the opponents have it, and grabs boost on the way. Needs botsync.exe running and a splitscreen P2 joined.")) {
        ind_begin();
        std::string hs = bs_helper_up() ? "helper up" : "run botsync.exe";
        std::string ps = bs_p2_present() ? "P2 found" : "no splitscreen P2";
        ui_note("Botsync: " + hs + "  |  " + ps, M_DIM);
        if (g_bs_status.size() > 0) ui_note("P2: " + g_bs_status, M_DIM);
        if (g_bs_verify.size() > 0) ui_note(g_bs_verify, M_DIM);
        if (g_tm_dev) ui_check("Diag: full throttle + boost on P2", "bs_diag", "Developer test of the P2 input plumbing.");
        ind_end();
    }
    if (ui_check("Human air roll (hold)", "nn_hold", "Holds air roll in one direction through the aerial like a player holding the air-roll button, steering on top. Looks human, but costs strength: in RocketSim the bot scored ~5% fewer goals and landed badly far more often with it on. Off by default.")) {
        ind_begin();
        ui_slider("Let go before landing", "nn_hold_land", 0.2, 1.2, 0.05, " s", "Stops rolling this long before it touches the floor, a wall or the ceiling, to land on its wheels. 0.3 = more roll (default); 0.6 = stronger (46% vs 37% of goals against the stock model in testing).");
        ui_slider("Start rolling above", "nn_hold_near", 50.0, 400.0, 10.0, " uu", "No air roll closer than this to the floor or a wall (right after takeoff, skimming a wall).");
        ui_slider("Let go before touch", "nn_hold_ball", 0.1, 1.0, 0.05, " s", "Stops rolling this long before it reaches the ball, to line up the hit, musty or reset. 0.3 = more roll (default); 0.5 = stronger.");
        ind_end();
    }
    ui_check("On-screen indicator", "nn_hud", "");
    end_card();
}

std::vector<std::string> g_tabs = {"Prediction", "Boost", "Cars", "Manual bot", "Autopilot", "Settings"};
bool tab_live(int64 i) {
    if (i == 0) return S("pr_on") || S("ic_on");
    if (i == 1) return S("bt_on") || S("eb_on");
    if (i == 2) return S("hb_on") || S("hud_on");
    if (i == 3) return S("ab_on") || S("st_on") || S("ad_on") || S("dm_on") || S("sf_on") || S("hf_on") || S("rc_on") || S("wd_on");
    if (i == 4) return S("nn_on");
    return false;
}

void draw_toasts() {
    int64 now = get_tickcount64();
    float64 y = 12.0;
    for (int64 i = g_toast_msg.size() - 1; i >= 0; i--) {
        float64 age = static_cast<float64>(now - g_toast_t[i]) / 1000.0;
        if (age > 3.0) continue;
        float64 a = min(1.0, age / 0.12) * clamp((3.0 - age) / 0.4, 0.0, 1.0);
        std::string m = lower_s(g_toast_msg[i]);
        float64 w = tfw(m, g_f_small) + 26.0;
        float64 x = SW - w - 12.0 + (1.0 - min(1.0, age / 0.15)) * 30.0;
        od_panel(x, y, w, 22.0, a);
        float64 pa = g_ui_a;
        g_ui_a = a;
        rr(x, y, 2.0, 22.0, M_ACC, 0.0);
        tf(m, x + 13.0, y + 4.0, M_TEXT, g_f_small);
        float64 life = clamp(1.0 - age / 3.0, 0.0, 1.0);
        acc_bar(x, y + 21.0, w * life, 1.0, 0.6);
        g_ui_a = pa;
        y = y + 28.0;
    }
}

void draw_attach_warning() {
    std::string a = "";
    std::string b = "";
    if (!g_attached && g_attach_problem == 1) { a = "odyssey: Rocket League is not running"; b = "start the game, odyssey attaches by itself"; }
    else if (!g_attached && g_attach_problem == 2) { a = "odyssey: Rocket League found, but its memory can't be read"; b = "close Rocket League and Perception, start Perception first, then the game, then load odyssey"; }
    else if (!g_attached && g_attach_problem == 4) { a = "odyssey: finding this Rocket League build's offsets"; b = g_rva_msg.size() > 0 ? g_rva_msg + "  (retrying, wait until the main menu has loaded)" : "wait until the main menu has loaded"; }
    else if (g_attached && g_attach_problem == 3) { a = "odyssey: attached, but no game data"; b = "this Rocket League build is not supported yet (new patch or different version)"; }
    if (a.size() == 0) return;
    float64 w = max(tfw(a, g_f_semi), tfw(b, g_f_small)) + 24.0;
    float64 x = 12.0; float64 y = 40.0;
    od_panel(x, y, w, 44.0, 1.0);
    acc_bar(x, y, 2.0, 44.0, 1.0);
    tf(a, x + 12.0, y + 6.0, M_WARN, g_f_semi);
    tf(b, x + 12.0, y + 24.0, M_SUB, g_f_small);
}
void draw_watermark() {
    if (!S("wm_on")) return;
    std::string st = g_attached ? (valid_ptr(g_ge) ? "in match" : "menu") : "no game";
    std::string s = "odyssey  |  rl " + st;
    if (g_nn_ready) s += "  |  Odyssey_Model";
    s += std::format("  |  {:.0f} fps  |  {:.1f} ms", get_fps(), g_draw_ms);
    float64 w = tfw(s, g_f_mono_s) + 20.0;
    float64 x = 12.0; float64 y = 12.0;
    od_panel(x, y, w, 22.0, 1.0);
    tf(s, x + 10.0, y + 5.0, color(226, 226, 234, 255), g_f_mono_s);
    tf("odyssey", x + 10.0, y + 5.0, M_ACC, g_f_mono_s);
}

bool g_kb_drag = false;
float64 g_kb_dx = 0.0; float64 g_kb_dy = 0.0;
struct KbRow { std::string name; std::string key; int64 kind; std::string mode; };
void kb_add(std::vector<KbRow>& v, const std::string& on, const std::string& name, const std::string& key, int64 kind, const std::string& mode) {
    if (!S(on)) return;
    KbRow r; r.name = name; r.key = key; r.kind = kind; r.mode = mode;
    v.push_back(r);
}
void draw_keybinds() {
    if (!S("kb_on")) return;
    std::vector<KbRow> rows;
    kb_add(rows, "nn_on", "autopilot", "nn_key", 40, gb("nn_toggle") ? "toggle" : "hold");
    kb_add(rows, "ab_on", "aerial", "ab_key", 0, "hold");
    kb_add(rows, "st_on", "strike", "st_key", 1, "hold");
    kb_add(rows, "ad_on", "air dribble", "ad_key", 2, "hold");
    kb_add(rows, "dm_on", "demolition", "dm_key", 10, "hold");
    kb_add(rows, "sf_on", "speed flip", "sf_key", 21, "press");
    kb_add(rows, "hf_on", "half flip", "hf_key", 22, "press");
    kb_add(rows, "rc_on", "recovery", "rc_key", 30, gb("rc_always") ? "always" : "hold");
    if (rows.size() == 0) return;
    float64 w = 190.0;
    float64 x = gv("kb_x") * SW / 100.0; float64 y = gv("kb_y") * SH / 100.0;
    float64 h = 24.0 + static_cast<float64>(rows.size()) * 17.0 + 4.0;
    if (g_menu && g_click && hover_raw(x, y, w, 22.0) && ui_free() && !g_drag_win) { g_kb_drag = true; g_kb_dx = g_mp.x - x; g_kb_dy = g_mp.y - y; g_click = false; }
    if (g_kb_drag) {
        if (g_down) {
            sv("kb_x", clamp((g_mp.x - g_kb_dx) / SW * 100.0, 0.0, 95.0));
            sv("kb_y", clamp((g_mp.y - g_kb_dy) / SH * 100.0, 0.0, 95.0));
        } else g_kb_drag = false;
    }
    od_panel(x, y, w, h, 1.0);
    tf("keybinds", x + (w - tfw("keybinds", g_f_semi)) * 0.5, y + 4.0, M_SUB, g_f_semi);
    rr(x + 8.0, y + 22.0, w - 16.0, 1.0, M_LINE, 0.0);
    for (int64 i = 0; i < rows.size(); i++) {
        float64 ry = y + 27.0 + static_cast<float64>(i) * 17.0;
        bool live = g_bot_active && g_last_kind == rows[i].kind;
        if (rows[i].kind == 21 || rows[i].kind == 22) live = g_bot_active && g_last_kind == rows[i].kind;
        bool armed = rows[i].kind == 40 && S("nn_toggle") && g_nn_toggled;
        color nc = live ? M_ACC : (armed ? M_ACC2 : color(214, 214, 224, 255));
        if (live) rr(x + 4.0, ry + 1.0, 2.0, 12.0, M_ACC, 0.0);
        tf(rows[i].name, x + 11.0, ry, nc, g_f_small);
        std::string k = "[" + key_label(static_cast<int64>(gv(rows[i].key))) + "]";
        if (rows[i].mode == "always") k = "[on]";
        std::string m = live ? "active" : (armed ? "armed" : rows[i].mode);
        tf(m, x + w - 10.0 - tfw(m, g_f_mono_s), ry + 1.0, live ? M_ACC : M_MUTED, g_f_mono_s);
        tf(k, x + w - 64.0 - tfw(k, g_f_mono_s), ry + 1.0, M_SUB, g_f_mono_s);
    }
}

void draw_menu() {
    if (g_open < 0.01) { g_tip = ""; return; }
    float64 ease = g_open * g_open * (3.0 - 2.0 * g_open);
    g_ui_a = ease;
    if (gv("win_x") < 0.0) { sv("win_x", floor((SW - WIN_W) * 0.5)); sv("win_y", floor((SH - WIN_H) * 0.5)); }
    float64 W = WIN_W; float64 H = WIN_H;
    if (gv("win_x") > SW - W) sv("win_x", max(0.0, floor(SW - W)));
    if (gv("win_y") > SH - H) sv("win_y", max(0.0, floor(SH - H)));
    float64 wx = gv("win_x");
    float64 wy = gv("win_y") + (1.0 - ease) * 8.0;
    if ((hover_raw(wx + RAIL_W, wy, W - RAIL_W - 260.0, HEAD_H) || hover_raw(wx, wy, RAIL_W, 50.0)) && g_click && ui_free() && !g_kb_drag) {
        g_drag_win = true; g_drag_dx = g_mp.x - wx; g_drag_dy = g_mp.y - wy;
    }
    if (g_drag_win) {
        if (g_down) { sv("win_x", clamp(g_mp.x - g_drag_dx, 0.0, SW - 120.0)); sv("win_y", clamp(g_mp.y - g_drag_dy, 0.0, SH - 60.0)); }
        else g_drag_win = false;
    }
    rr(wx, wy, W, H, M_BG, 0.0);
    rro(wx - 1.0, wy - 1.0, W + 2.0, H + 2.0, color(0, 0, 0, 255), 0.0);
    rro(wx, wy, W, H, M_BORDER, 0.0);
    top_line(wx + 1.0, wy + 1.0, W - 2.0, 2.0, 1.0);

    rr(wx + 1.0, wy + 3.0, RAIL_W - 1.0, H - 4.0, M_RAIL, 0.0);
    rr(wx + RAIL_W, wy + 3.0, 1.0, H - 4.0, M_LINE, 0.0);
    std::string logo = "OD";
    tf(logo, wx + (RAIL_W - tfw(logo, g_f_head)) * 0.5, wy + 12.0, M_ACC, g_f_head);
    rr(wx + 14.0, wy + 40.0, RAIL_W - 28.0, 1.0, M_LINE, 0.0);
    int64 nt = g_tabs.size();
    int64 cur = static_cast<int64>(gv("tab"));
    if (cur < 0 || cur >= nt) { cur = 0; sv("tab", 0.0); }
    float64 ty0 = wy + 52.0;
    float64 th = 44.0;
    float64 ti = anim_to(900001, static_cast<float64>(cur), 18.0);
    rr(wx + 1.0, ty0 + ti * th, RAIL_W - 1.0, th, color(255, 255, 255, 6), 0.0);
    acc_bar(wx + 1.0, ty0 + ti * th + 10.0, 2.0, th - 20.0, 1.0);
    std::string hover_tab = "";
    float64 hover_tab_y = 0.0;
    for (int64 i = 0; i < nt; i++) {
        float64 iy = ty0 + static_cast<float64>(i) * th;
        bool hv = hover_raw(wx, iy, RAIL_W, th);
        if (hv && g_click && ui_free() && i != cur) { sv("tab", static_cast<float64>(i)); g_click = false; }
        if (hv) { hover_tab = lower_s(g_tabs[i]); hover_tab_y = iy; }
        float64 sel = 1.0 - clamp(abs(ti - static_cast<float64>(i)), 0.0, 1.0);
        float64 hh = anim_to(910000 + i, hv ? 1.0 : 0.0, 20.0);
        icon(i, wx + RAIL_W * 0.5, iy + th * 0.5, mix(mix(M_DIM, M_SUB, hh), M_ACC, sel));
        if (tab_live(i)) fcirc(wx + RAIL_W - 11.0, iy + 12.0, 1.8, ua(sel > 0.5 ? M_ACC : M_MUTED));
    }

    float64 hx0 = wx + RAIL_W + 18.0;
    std::string title = lower_s(g_tabs[cur]);
    tf(title, hx0, wy + 12.0, M_TEXT, g_f_head);
    std::string crumb = "odyssey / " + title;
    std::string skey = std::to_string(cur);
    if (!g_sub.contains(skey)) g_sub[skey] = 0.0;
    std::vector<std::string> subs;
    if (cur == 3) { subs.push_back("ball"); subs.push_back("movement"); }
    int64 sp = static_cast<int64>(g_sub[skey]);
    if (sp < 0 || sp >= imax(1, subs.size())) sp = 0;
    if (subs.size() > 0) {
        float64 ox = wx + W - 18.0;
        for (int64 i = subs.size() - 1; i >= 0; i--) {
            float64 sw = tfw(subs[i], g_f_semi);
            ox = ox - sw;
            bool hv = hover_raw(ox - 6.0, wy + 8.0, sw + 12.0, 26.0);
            if (hv && g_click && ui_free() && i != sp) { g_sub[skey] = static_cast<float64>(i); sp = i; g_click = false; }
            float64 s1 = anim_to(930000 + cur * 10 + i, i == sp ? 1.0 : 0.0, 18.0);
            tf(subs[i], ox, wy + 14.0, mix(hv ? M_SUB : M_MUTED, M_TEXT, s1), g_f_semi);
            acc_bar(ox, wy + 31.0, sw * s1, 1.0, s1);
            ox = ox - 18.0;
        }
    }
    rr(wx + RAIL_W + 1.0, wy + HEAD_H, W - RAIL_W - 2.0, 1.0, M_LINE, 0.0);

    float64 vx = wx + RAIL_W + 16.0; float64 vy = wy + HEAD_H + 18.0;
    float64 vw = W - RAIL_W - 32.0; float64 vh = H - HEAD_H - 18.0 - FOOT_H - 6.0;
    int64 page = cur * 10 + sp;
    if (page != g_page_prev) { g_scroll = 0.0; g_scroll_a = 0.0; g_page_prev = page; g_pick = ""; g_card_h.clear(); g_page_t = 0.0; }
    g_page_t = min(1.0, g_page_t + g_dt * 6.0);
    if (hover_raw(vx, vy, vw, vh) && g_pick.size() == 0 && g_wheel != 0.0) {
        float64 notches = g_wheel;
        if (abs(notches) > 6.0) notches = notches / 120.0;
        g_scroll = g_scroll - clamp(notches, -3.0, 3.0) * 60.0;
    }
    float64 gap = 14.0;
    g_col_w = (vw - gap) * 0.5;
    float64 pe = g_page_t * g_page_t * (3.0 - 2.0 * g_page_t);
    g_col_x[0] = vx; g_col_x[1] = vx + g_col_w + gap;
    g_col_y[0] = vy - g_scroll_a + (1.0 - pe) * 6.0;
    g_col_y[1] = g_col_y[0];
    float64 ystart = g_col_y[0];
    g_card_i = 0;
    clip(vx - 4.0, vy - 12.0, vw + 8.0, vh + 12.0);
    g_vp_on = true; g_vp_x = vx - 4.0; g_vp_y = vy - 12.0; g_vp_w = vw + 8.0; g_vp_h = vh + 12.0;
    g_ui_a = ease * pe;
    if (cur == 0) page_prediction(sp);
    else if (cur == 1) page_boost(sp);
    else if (cur == 2) page_cars(sp);
    else if (cur == 3) page_bots(sp);
    else if (cur == 4) page_autopilot(sp);
    else page_settings(sp);
    g_ui_a = ease;
    g_vp_on = false;
    clip_pop();
    float64 content_h = max(g_col_y[0], g_col_y[1]) - ystart;
    float64 max_scroll = max(0.0, content_h - vh);
    g_scroll = clamp(g_scroll, 0.0, max_scroll);
    g_scroll_a = clamp(g_scroll_a + (g_scroll - g_scroll_a) * (1.0 - exp(-18.0 * g_dt)), 0.0, max_scroll);
    if (max_scroll > 0.0) {
        float64 sh = max(30.0, vh * vh / (content_h + 1.0));
        float64 tp = (vh - sh) * (g_scroll_a / max_scroll);
        rr(wx + W - 6.0, vy + tp, 2.0, sh, uaa(M_ACC, 0.7), 0.0);
        if (g_scroll_a < max_scroll - 2.0) {
            std::vector<color> fg = {color(10, 10, 13, 0), uaa(M_BG, 1.0)};
            grad(vx - 4.0, vy + vh - 22.0, vw + 8.0, 22.0, fg, false);
        }
    }

    float64 fy = wy + H - FOOT_H;
    rr(wx + RAIL_W + 1.0, fy, W - RAIL_W - 2.0, 1.0, M_LINE, 0.0);
    tf("v0.8", wx + RAIL_W + 14.0, fy + 5.0, M_DIM, g_f_mono_s);
    bool inm = valid_ptr(g_ge);
    color stc = g_attached ? (inm ? M_OK : M_ACC) : M_WARN;
    std::string sts = g_attached ? (inm ? "in match" : "attached") : "waiting for game";
    if (g_bot_active) sts = sts + "  |  " + lower_s(bot_state_get());
    float64 sx = wx + RAIL_W + 120.0;
    fcirc(sx, fy + 12.0, 2.5, ua(stc));
    std::string stc2 = sts.size() > 64 ? sts.substr(0, 64) : sts;
    tf(stc2, sx + 9.0, fy + 5.0, M_MUTED, g_f_mono_s);
    std::string fp = std::format("{:.0f} fps", get_fps());
    tf(fp, wx + W - 14.0 - tfw(fp, g_f_mono_s), fy + 5.0, M_DIM, g_f_mono_s);

    df_drawer(wx, wy, W, H);

    if (hover_tab.size() > 0) {
        float64 tw = tfw(hover_tab, g_f_small) + 16.0;
        float64 tx = wx + RAIL_W + 6.0; float64 tyy = hover_tab_y + 12.0;
        rr(tx, tyy, tw, 20.0, color(8, 8, 11, 250), 0.0);
        rro(tx, tyy, tw, 20.0, M_BORDER, 0.0);
        tf(hover_tab, tx + 8.0, tyy + 3.0, M_SUB, g_f_small);
    }
    draw_picker();
    draw_tip();
    float64 cx = g_mp.x; float64 cy = g_mp.y;
    tri(cx, cy, cx, cy + 14.0, cx + 10.0, cy + 10.0, ua(color(0, 0, 0, 220)), 2.5, false);
    tri(cx, cy, cx, cy + 14.0, cx + 10.0, cy + 10.0, ua(M_ACC2), 1.0, true);
    g_ui_a = 1.0;
}

void draw_debug(int64 now) {
    if (!S("dbg")) return;
    std::vector<std::string> l;
    l.push_back(std::format("pc {:x} car {:x} cam {:x} ge {:x}", g_pc, g_car, g_cam, g_ge));
    l.push_back(std::format("ball {:.0f} {:.0f} {:.0f}  v {:.0f} {:.0f} {:.0f}  w {:.2f} {:.2f} {:.2f}", g_bx, g_by, g_bz, g_bvx, g_bvy, g_bvz, g_bwx, g_bwy, g_bwz));
    l.push_back(std::format("pred steps {} bounces {} land {} goal {} ic {}", g_px.size(), g_pbounce.size(), g_land_step, g_goal_step, g_ic_step));
    l.push_back(std::format("pred err 1s {:.1f}  bot {}", g_pred_err, bot_state_get()));
    if (g_local_idx >= 0) {
        CarS c = g_cars[g_local_idx];
        uint32 fl = g_g.ru32(c.a + V_FLAGS);
        l.push_back(std::format("car {:.0f} {:.0f} {:.0f} boost {:.0f} flags {:x} team {}", c.px, c.py, c.pz, c.boost, fl, c.team));
    }
    g_pad_m.lock();
    int64 picked = 0;
    for (int64 i = 0; i < g_pads.size(); i++) if (g_pads[i].picked) picked++;
    l.push_back(std::format("pads {} picked {}", g_pads.size(), picked));
    for (int64 i = 0; i < g_pads.size(); i++) {
        if (!g_pads[i].picked) continue;
        l.push_back(std::format("  pad {:.0f},{:.0f} sig {:x} age {:.1f}s known {}", g_pads[i].x, g_pads[i].y, g_pads[i].sig, static_cast<float64>(now - g_pads[i].t_pick) / 1000.0, g_pads[i].known));
    }
    g_pad_m.unlock();
    float64 y = 120.0;
    rr(14.0, y - 6.0, 560.0, static_cast<float64>(l.size()) * 16.0 + 12.0, color(10, 11, 14, 200), 6.0);
    for (int64 i = 0; i < l.size(); i++) txt(l[i], 22.0, y + static_cast<float64>(i) * 16.0, C(0.85, 0.9, 0.95, 1.0), g_f_tiny);
}

layer_t g_layer;
frame_t g_frame;
bool g_cap_on = false;
vec2 g_cap_size = vec2(0.0, 0.0);
void set_capture(bool on) {
    vec2 vs = vec2(SW, SH);
    if (on && (vs.x != g_cap_size.x || vs.y != g_cap_size.y)) {
        g_frame.set_pos(vec2(0.0, 0.0));
        g_frame.set_size(vs);
        g_cap_size = vs;
    }
    if (on == g_cap_on) return;
    if (!on) { g_frame.set_size(vec2(2.0, 2.0)); g_cap_size = vec2(0.0, 0.0); }
    g_layer.set_visible(on);
    if (on) g_layer.promote_to_top();
    g_cap_on = on;
}

std::string car_label(CarS& c) { if (c.name.size() > 0) return c.name; return c.team == 0 ? "blue" : "orange"; }

void draw_commit() {
    if (!S("oc_on") || g_eta.size() != g_cars.size()) return;
    int64 best = -1;
    for (int64 i = 0; i < g_cars.size(); i++) {
        if (g_cars[i].team == g_local_team || g_eta[i].step < 0) continue;
        if (best < 0 || g_eta[i].step < g_eta[best].step) best = i;
    }
    if (best < 0) return;
    float64 t = eta_s(best);
    if (t > gv("oc_secs")) return;
    bool beats = t < eta_s(g_local_idx);
    color col = beats ? M_ACC : wmul(M_ACC, 0.55);
    CarS c = g_cars[best];
    float64 pulse = 0.5 + 0.5 * sin(static_cast<float64>(now_ms()) / 110.0);
    float64 z = max(2.0, c.pz - 16.0);
    ring3(c.px, c.py, z, 0.0, 0.0, 1.0, 95.0, col, 2.6, 32);
    ring3(c.px, c.py, z, 0.0, 0.0, 1.0, 95.0 + 18.0 * pulse, wmul(col, 0.35 + 0.4 * (1.0 - pulse)), 1.6, 32);
    float64 sx = 0.0; float64 sy = 0.0;
    if (proj(c.px, c.py, c.pz + 150.0, sx, sy))
        txtc((beats ? "FIRST  " : "going  ") + fmt1(t) + "s" + (g_eta[best].air ? "  air" : ""), sx, sy - 8.0, col, g_f_label);
}

int64 g_rot_role = 0;
int64 g_rot_team = 1;
void update_rotation() {
    g_rot_role = 0; g_rot_team = 1;
    if (!S("rot_on") || g_local_idx < 0 || g_eta.size() != g_cars.size()) return;
    float64 me = eta_s(g_local_idx);
    int64 ahead = 0; int64 n = 0;
    for (int64 i = 0; i < g_cars.size(); i++) {
        if (g_cars[i].team != g_local_team) continue;
        n++;
        if (i != g_local_idx && eta_s(i) + 0.05 < me) ahead++;
    }
    g_rot_team = n;
    if (n < 2) return;
    g_rot_role = ahead + 1;
}
void draw_rotation_world() {
    if (g_rot_role < 2) return;
    float64 gy = g_local_team == 0 ? -5120.0 : 5120.0;
    float64 px = (g_bx >= 0.0 ? -1.0 : 1.0) * 720.0;
    float64 py = gy * 0.86;
    color col = wmul(M_ACC, 0.9);
    ring3(px, py, 4.0, 0.0, 0.0, 1.0, 130.0, col, 2.2, 32);
    float64 sx = 0.0; float64 sy = 0.0;
    if (proj(px, py, 120.0, sx, sy)) txtc("back post", sx, sy, col, g_f_label);
}
void draw_rotation_banner() {
    if (g_rot_role < 1) return;
    std::string s = g_rot_role == 1 ? "1st man  |  challenge" : (g_rot_role == 2 ? "2nd man  |  support / back post" : "3rd man  |  back post");
    color c = M_ACC;
    float64 w = tfw(s, g_f_mono) + 30.0;
    float64 x = SW * 0.5 - w * 0.5; float64 y = SH - 120.0;
    od_panel(x, y, w, 24.0, 1.0);
    rr(x, y, 2.0, 24.0, c, 0.0);
    tf(s, x + 16.0, y + 4.0, c, g_f_mono);
}

bool g_ko_active = false;
int64 g_ko_move_t = 0;
int64 g_ko_show_until = 0;
std::vector<float64> g_ko_sx; std::vector<float64> g_ko_sy;
std::vector<std::string> g_ko_call;
std::string g_ko_text = "";
void kickoff_update(int64 now) {
    if (!S("ko_on") || !g_ball_ok) { g_ko_active = false; return; }
    float64 bsp = sqrt(g_bvx * g_bvx + g_bvy * g_bvy + g_bvz * g_bvz);
    bool at_center = abs(g_bx) < 5.0 && abs(g_by) < 5.0 && g_bz < 120.0 && bsp < 1.0;
    if (at_center && !g_ko_active) {
        g_ko_active = true; g_ko_move_t = 0; g_ko_text = "";
        g_ko_sx.clear(); g_ko_sy.clear(); g_ko_call.clear();
        for (int64 i = 0; i < g_cars.size(); i++) { g_ko_sx.push_back(g_cars[i].px); g_ko_sy.push_back(g_cars[i].py); g_ko_call.push_back(""); }
    }
    if (!g_ko_active) return;
    if (!at_center) { g_ko_active = false; return; }
    if (g_ko_sx.size() != g_cars.size()) { g_ko_active = false; return; }
    if (g_ko_move_t == 0) {
        for (int64 i = 0; i < g_cars.size(); i++) {
            if (g_cars[i].team == g_local_team) continue;
            if (sqrt(g_cars[i].vx * g_cars[i].vx + g_cars[i].vy * g_cars[i].vy) > 150.0) { g_ko_move_t = now; break; }
        }
        return;
    }
    if (g_ko_text.size() > 0 || now - g_ko_move_t < 350) return;
    std::string out = "";
    for (int64 i = 0; i < g_cars.size(); i++) {
        CarS c = g_cars[i];
        if (c.team == g_local_team) continue;
        float64 sp = sqrt(c.vx * c.vx + c.vy * c.vy);
        float64 moved = sqrt((c.px - g_ko_sx[i]) * (c.px - g_ko_sx[i]) + (c.py - g_ko_sy[i]) * (c.py - g_ko_sy[i]));
        float64 bx = -c.px; float64 by = -c.py; float64 bl = max(1.0, sqrt(bx * bx + by * by));
        float64 cosb = sp > 1.0 ? (c.vx * bx + c.vy * by) / (sp * bl) : 0.0;
        float64 cyy = c.py >= 0.0 ? 4096.0 : -4096.0; float64 cxx = c.px >= 0.0 ? 3072.0 : -3072.0;
        float64 kx = cxx - c.px; float64 ky = cyy - c.py; float64 kl = max(1.0, sqrt(kx * kx + ky * ky));
        float64 cosk = sp > 1.0 ? (c.vx * kx + c.vy * ky) / (sp * kl) : 0.0;
        std::string call = "cheat";
        if (moved < 150.0 && sp < 300.0) call = "FAKE";
        else if (cosb > 0.85 && sp > 700.0) call = "GO";
        else if (cosk > 0.9 && cosb < 0.6) call = "boost";
        g_ko_call[i] = call;
        out = out + (out.size() > 0 ? "  |  " : "") + car_label(c) + ": " + call;
    }
    g_ko_text = out;
    g_ko_show_until = now + 2500;
}
void draw_kickoff_world() {
    if (!g_ko_active || g_ko_text.size() == 0) return;
    for (int64 i = 0; i < g_cars.size() && i < g_ko_call.size(); i++) {
        if (g_ko_call[i].size() == 0) continue;
        CarS c = g_cars[i];
        float64 sx = 0.0; float64 sy = 0.0;
        color col = M_ACC;
        if (proj(c.px, c.py, c.pz + 170.0, sx, sy)) txtc(g_ko_call[i], sx, sy, col, g_f_big);
    }
}
void draw_kickoff_banner(int64 now) {
    if (g_ko_text.size() == 0 || now > g_ko_show_until) return;
    std::string s = "kickoff  |  " + g_ko_text;
    float64 w = tfw(s, g_f_mono) + 30.0;
    float64 x = SW * 0.5 - w * 0.5; float64 y = 120.0;
    od_panel(x, y, w, 24.0, 1.0);
    rr(x, y, 2.0, 24.0, M_ACC, 0.0);
    tf(s, x + 16.0, y + 4.0, M_TEXT, g_f_mono);
}

void draw_shot_line() {
    if (!S("sl_on") || g_local_idx < 0 || !g_ball_ok) return;
    CarS c = g_cars[g_local_idx];
    float64 dx = g_bx - c.px; float64 dy = g_by - c.py;
    float64 dl = sqrt(dx * dx + dy * dy);
    if (dl < 1.0 || dl > gv("sl_dist")) return;
    dx = dx / dl; dy = dy / dl;
    float64 gy = g_local_team == 0 ? 5120.0 : -5120.0;
    float64 toward = (gy - g_by) * dy;
    float64 ex = g_bx + dx * 1800.0; float64 ey = g_by + dy * 1800.0;
    color col = C(0.75, 0.75, 0.8, 0.55);
    bool on = false;
    if (toward > 0.0) {
        float64 t = (gy - g_by) / dy;
        float64 gx = g_bx + dx * t;
        if (abs(gx) < 4096.0) { ex = gx; ey = gy; }
        on = abs(gx) < 800.0;
        if (on) col = wmul(M_ACC, 0.95);
    }
    line3(g_bx, g_by, max(20.0, g_bz), ex, ey, max(20.0, min(g_bz, 600.0)), col, on ? 2.4 : 1.4);
    if (on) ring3(ex, ey, max(20.0, min(g_bz, 600.0)), 0.0, 1.0, 0.0, 70.0, col, 2.0, 24);
}

std::string mmr_cut(const std::string& s, int64 n) { return s.size() > n ? s.substr(0, n - 1) + "." : s; }
void draw_mmr_board() {
    if (!S("mmr_on") || g_cars.size() == 0) return;
    if (S("mmr_tab") && !key_raw_down(9)) return;
    int64 pl = mmr_playlist();
    float64 w = 470.0; float64 rh = 20.0;
    float64 h = 34.0 + static_cast<float64>(g_cars.size()) * rh + 2.0 * 22.0 + 6.0;
    float64 x = SW * 0.5 - w * 0.5; float64 y = 130.0;
    od_panel(x, y, w, h, 1.0);
    tf(lower_s(playlist_name(pl)), x + 14.0, y + 8.0, M_ACC, g_f_semi);
    std::string hd = "rank              mmr    games";
    tf("rank", x + 190.0, y + 9.0, M_MUTED, g_f_mono_s);
    tf("mmr", x + w - 120.0, y + 9.0, M_MUTED, g_f_mono_s);
    tf("games", x + w - 58.0, y + 9.0, M_MUTED, g_f_mono_s);
    float64 cy = y + 30.0;
    for (int64 team = 0; team < 2; team++) {
        tf(team == 0 ? "blue" : "orange", x + 14.0, cy + 2.0, team == g_local_team ? M_ACC : M_SUB, g_f_mono_s);
        rr(x + 64.0, cy + 9.0, w - 78.0, 1.0, M_LINE, 0.0);
        cy = cy + 22.0;
        for (int64 i = 0; i < g_cars.size(); i++) {
            CarS c = g_cars[i];
            if (c.team != team) continue;
            MmrEntry m;
            bool ok = c.key.size() > 0 && mmr_lookup(c.key, pl, m);
            color nc = c.local ? M_ACC : M_TEXT;
            tf(mmr_cut(c.name.size() > 0 ? c.name : "player", 22), x + 14.0, cy, nc, g_f_body);
            if (ok) {
                bool unranked = m.tier == 0;
                tf(rank_name(m.tier, m.div), x + 190.0, cy + 1.0, unranked ? M_MUTED : M_SUB, g_f_small);
                std::string mv = std::format("{:.0f}", mmr_value(m));
                tf(mv, x + w - 92.0 - tfw(mv, g_f_mono), cy + 1.0, M_TEXT, g_f_mono);
                std::string gm = std::to_string(m.games);
                tf(gm, x + w - 20.0 - tfw(gm, g_f_mono_s), cy + 2.0, M_MUTED, g_f_mono_s);
            } else {
                tf("not synced yet", x + 190.0, cy + 1.0, M_DIM, g_f_small);
            }
            cy = cy + rh;
        }
    }
}
void draw_scout_board() {
    if (!S("sc_on") || g_cars.size() == 0) return;
    if (S("sc_tab") && !key_raw_down(9)) return;
    float64 w = 640.0; float64 rh = 20.0;
    float64 h = 34.0 + static_cast<float64>(g_cars.size()) * rh + 2.0 * 22.0 + 6.0;
    float64 x = SW * 0.5 - w * 0.5;
    float64 y = (S("mmr_on") ? 130.0 + 34.0 + static_cast<float64>(g_cars.size()) * 20.0 + 2.0 * 22.0 + 6.0 + 10.0 : 130.0);
    od_panel(x, y, w, h, 1.0);
    tf("lobby scout", x + 14.0, y + 8.0, M_ACC, g_f_semi);
    tf("fov  dist  height  angle  stiff", x + 170.0, y + 9.0, M_MUTED, g_f_mono_s);
    tf("steer  air  deadzone", x + 400.0, y + 9.0, M_MUTED, g_f_mono_s);
    tf("party", x + w - 58.0, y + 9.0, M_MUTED, g_f_mono_s);
    std::vector<uint64> lead;
    std::vector<int64> lead_n;
    for (int64 i = 0; i < g_cars.size(); i++) {
        uint64 pri = valid_ptr(g_cars[i].a) ? g_g.ru64(g_cars[i].a + V_PRI) : 0;
        uint64 id = valid_ptr(pri) ? (g_g.ru64(pri + PRI_PARTY) ^ g_g.ru64(pri + PRI_PARTY + 8)) : 0;
        if (id == 0) continue;
        bool seen = false;
        for (int64 k = 0; k < lead.size(); k++) if (lead[k] == id) { lead_n[k] = lead_n[k] + 1; seen = true; }
        if (!seen) { lead.push_back(id); lead_n.push_back(1); }
    }
    float64 cy = y + 30.0;
    for (int64 team = 0; team < 2; team++) {
        tf(team == 0 ? "blue" : "orange", x + 14.0, cy + 2.0, team == g_local_team ? M_ACC : M_SUB, g_f_mono_s);
        rr(x + 64.0, cy + 9.0, w - 78.0, 1.0, M_LINE, 0.0);
        cy = cy + 22.0;
        for (int64 i = 0; i < g_cars.size(); i++) {
            CarS c = g_cars[i];
            if (c.team != team) continue;
            uint64 pri = valid_ptr(c.a) ? g_g.ru64(c.a + V_PRI) : 0;
            tf(mmr_cut(c.name.size() > 0 ? c.name : "player", 18), x + 14.0, cy, c.local ? M_ACC : M_TEXT, g_f_body);
            if (valid_ptr(pri)) {
                uint64 q = pri + PRI_CAMSET;
                float64 fov = g_g.rf32(q);
                if (fov > 1.0) tf(std::format("{:3.0f}  {:4.0f}  {:5.0f}  {:5.1f}  {:5.2f}", fov, g_g.rf32(q + 12), g_g.rf32(q + 4), g_g.rf32(q + 8), g_g.rf32(q + 16)), x + 170.0, cy + 1.0, M_TEXT, g_f_mono_s);
                else tf("no camera data", x + 170.0, cy + 1.0, M_DIM, g_f_small);
                tf(std::format("{:4.2f}  {:4.2f}  {:5.2f}", g_g.rf32(pri + PRI_STEERSENS), g_g.rf32(pri + PRI_AIRSENS), g_g.rf32(pri + PRI_DODGEDZ)), x + 400.0, cy + 1.0, M_SUB, g_f_mono_s);
                if ((g_g.ru32(pri + PRI_FLAGS) & 0x200u) != 0) tf("AWAY", x + 540.0, cy + 1.0, M_WARN, g_f_mono_s);
                uint64 id = g_g.ru64(pri + PRI_PARTY) ^ g_g.ru64(pri + PRI_PARTY + 8);
                for (int64 k = 0; k < lead.size(); k++) if (id != 0 && lead[k] == id && lead_n[k] > 1) tf(std::format("P{}", k + 1), x + w - 50.0, cy + 1.0, M_ACC, g_f_mono_s);
            }
            cy = cy + rh;
        }
    }
}
void draw_mmr_cars() {
    if (!S("mmr_on") || !S("mmr_cars")) return;
    int64 pl = mmr_playlist();
    for (int64 i = 0; i < g_cars.size(); i++) {
        CarS c = g_cars[i];
        if (c.local || c.key.size() == 0) continue;
        MmrEntry m;
        if (!mmr_lookup(c.key, pl, m)) continue;
        float64 sx = 0.0; float64 sy = 0.0;
        if (!proj(c.px, c.py, c.pz + 230.0, sx, sy)) continue;
        txtc(rank_short(m.tier, m.div) + std::format("  {:.0f}", mmr_value(m)), sx, sy, wmul(M_ACC, 0.95), g_f_label);
    }
}

void draw_duo_badges() {
    if (!S("duo_on")) return;
    g_duo_m.lock();
    std::unordered_map<std::string, int64> linked = g_duo_linked;
    g_duo_m.unlock();
    if (linked.size() == 0) return;
    color acc = acc_c();
    for (int64 i = 0; i < g_cars.size(); i++) {
        CarS c = g_cars[i];
        if (c.local || c.key.size() == 0 || !linked.contains(c.key)) continue;
        float64 sx = 0.0; float64 sy = 0.0;
        if (!proj(c.px, c.py, c.pz + (S("mmr_on") && S("mmr_cars") ? 300.0 : 230.0), sx, sy)) continue;
        std::string t = linked[c.key] == 1 ? "ODYSSEY  AUTOPILOT" : "ODYSSEY";
        float64 w = txw(t, g_f_label) + 18.0;
        float64 h = 20.0;
        rr(sx - w * 0.5, sy - h * 0.5, w, h, color(12, 10, 14, 200), 5.0);
        rr(sx - w * 0.5, sy + h * 0.5 - 2.0, w, 2.0, acc, 0.0);
        txtc(t, sx, sy - 7.0, acc, g_f_label);
    }
}

void frame_world(int64 now) {
    read_state();
    read_camera();
    bool reads = S("oc_on") || S("rot_on") || S("ko_on");
    if (S("pr_on") || S("ic_on") || S("pr_goalwarn") || reads) {
        float64 secs = gv("pr_secs");
        if (S("ic_on") || reads) secs = max(secs, 4.0);
        simulate(secs);
        pred_check(now);
        if (S("ic_on")) find_intercept(); else g_ic_step = -1;
    } else { g_px.clear(); g_py.clear(); g_pz.clear(); g_ic_step = -1; g_goal_step = -1; }
    if (!cam_ok || !valid_ptr(g_ge)) return;
    if (S("bt_on")) update_pads(now);
    draw_boost_timers(now);
    draw_hitboxes();
    if (S("pr_on")) {
        int64 keep = static_cast<int64>(gv("pr_secs") / SIM_DT);
        if (g_px.size() > keep && S("ic_on")) {
            std::vector<float64> sx = g_px; std::vector<float64> sy = g_py; std::vector<float64> sz = g_pz;
            g_px.resize(keep); g_py.resize(keep); g_pz.resize(keep);
            int64 gs = g_goal_step; int64 ls = g_land_step;
            if (g_goal_step >= keep) g_goal_step = -1;
            if (g_land_step >= keep) g_land_step = -1;
            draw_prediction();
            g_px = sx; g_py = sy; g_pz = sz; g_goal_step = gs; g_land_step = ls;
        } else draw_prediction();
    }
    if (S("ic_on")) draw_intercept();
    compute_etas();
    update_rotation();
    kickoff_update(now);
    draw_commit();
    draw_rotation_world();
    draw_kickoff_world();
    draw_shot_line();
    draw_mmr_cars();
    draw_duo_badges();
    draw_enemy_boost();
    draw_enemy_inputs();
    draw_bot_target();
    ui_begin();
    g_left_y = S("wm_on") ? 44.0 : 12.0;
    draw_rotation_banner();
    draw_mmr_board();
    draw_scout_board();
    draw_kickoff_banner(now);
    draw_reset_banner();
    draw_autopilot_pill();
    draw_goal_banner();
    draw_hud();
    ui_end();
}

int64 load_font(const std::string& path, float64 size) {
    std::vector<uint32> ranges;
    return create_font(path, size, true, false, ranges);
}
int64 font_or(int64 f) { if (f == 0) return get_font18(); return f; }
void load_fonts(float64 k) {
    g_f_tiny = font_or(load_font("C:/Windows/Fonts/seguisb.ttf", 12.0 * k));
    g_f_label = font_or(load_font("C:/Windows/Fonts/seguisb.ttf", 14.0 * k));
    g_f_big = font_or(load_font("C:/Windows/Fonts/segoeuib.ttf", 18.0 * k));
    g_f_semi = font_or(load_font("C:/Windows/Fonts/seguisb.ttf", 12.0 * k));
    g_f_cap = font_or(load_font("C:/Windows/Fonts/seguisb.ttf", 10.5 * k));
    g_f_head = font_or(load_font("C:/Windows/Fonts/seguisb.ttf", 15.0 * k));
    g_f_body = font_or(load_font("C:/Windows/Fonts/segoeui.ttf", 12.5 * k));
    g_f_small = font_or(load_font("C:/Windows/Fonts/segoeui.ttf", 11.5 * k));
    g_f_mono = font_or(load_font("C:/Windows/Fonts/consola.ttf", 12.0 * k));
    g_f_mono_s = font_or(load_font("C:/Windows/Fonts/consola.ttf", 11.0 * k));
    g_us_fonts = k;
}
float64 ui_scale_target() {
    float64 v = gv("ui_scale");
    if (v <= 0.0) v = clamp(floor(SH / 1080.0 * 20.0 + 0.5) / 20.0, 1.0, 2.5);
    return clamp(v, 0.75, 2.5);
}

int64 g_f_stage = 0;
int64 g_f_stage_s = 0;
float64 g_stage_a = 0.0;
float64 g_stage_t0 = 0.0;
color ca(color c, float64 a) { return color(c.r, c.g, c.b, static_cast<int64>(clamp(a, 0.0, 255.0))); }
void load_stage_fonts() {
    g_f_stage = font_or(load_font("C:/Windows/Fonts/bahnschrift.ttf", SH * 0.062));
    g_f_stage_s = font_or(load_font("C:/Windows/Fonts/seguisb.ttf", SH * 0.0115));
}
float64 hash01(float64 n) { float64 v = sin(n * 12.9898) * 43758.5453; return v - floor(v); }
void draw_stage() {
    bool on = S("stage_on") && g_attached && g_in_main_menu && !valid_ptr(g_ge);
    g_stage_a = clamp(g_stage_a + (on ? g_dt * 1.6 : -g_dt * 4.0), 0.0, 1.0);
    if (g_stage_a <= 0.001) return;
    float64 a = g_stage_a * g_stage_a * (3.0 - 2.0 * g_stage_a);
    float64 t = static_cast<float64>(get_tickcount64()) / 1000.0;
    color acc = acc_c();
    color blk = color(6, 6, 9, 255);
    color ink = color(238, 236, 242, 255);

    std::vector<color> top = {ca(blk, 215.0 * a), ca(blk, 120.0 * a), ca(blk, 0.0)};
    draw_gradient_rect(vec2(0.0, 0.0), vec2(SW, SH * 0.34), top, 0.0, false);
    std::vector<color> bot = {ca(blk, 0.0), ca(blk, 120.0 * a)};
    draw_gradient_rect(vec2(0.0, SH * 0.88), vec2(SW, SH * 0.12), bot, 0.0, false);

    std::string word = "ODYSSEY";
    float64 track = SH * 0.016;
    float64 wh = get_text_size(g_f_stage, word).y;
    float64 tw = 0.0;
    for (int64 i = 0; i < word.size(); i++) tw += get_text_size(g_f_stage, word.substr(i, 1)).x + (i + 1 < word.size() ? track : 0.0);
    float64 cx = SW * 0.5;
    float64 wy = SH * 0.05;
    float64 x = cx - tw * 0.5;
    for (int64 i = 0; i < word.size(); i++) {
        std::string ch = word.substr(i, 1);
        float64 gw = get_text_size(g_f_stage, ch).x;
        if (i == 0) {
            float64 th = wh * 0.085;
            float64 rr_ = wh * 0.335;
            float64 rx = x + gw * 0.5;
            float64 ry = wy + wh * 0.444;
            float64 rot = t * 22.0;
            float64 pulse = 0.5 + 0.5 * sin(t * 0.9);
            draw_arc(vec2(rx, ry), vec2(rr_, rr_), rot + 30.0, 300.0, ca(ink, 255.0 * a), th, false);
            float64 ga = (rot + 15.0) * 3.14159 / 180.0;
            for (int64 k = 0; k < 6; k++) {
                float64 f = static_cast<float64>(k) / 5.0;
                float64 d = rr_ * (0.15 + f * 1.0);
                float64 px = rx + cos(ga) * d + sin(ga) * rr_ * 0.25 * (1.0 - f);
                float64 py = ry + sin(ga) * d - cos(ga) * rr_ * 0.25 * (1.0 - f);
                draw_circle(vec2(px, py), rr_ * (0.042 + 0.065 * f), ca(acc, 230.0 * a), 1.0, true);
            }
            float64 bx = rx + cos(ga) * rr_ * 1.35;
            float64 by = ry + sin(ga) * rr_ * 1.35;
            draw_circle(vec2(bx, by), rr_ * 0.26, ca(acc, 120.0 * a * (0.6 + 0.4 * pulse)), 1.0, true);
            draw_circle(vec2(bx, by), rr_ * 0.20, ca(acc, 255.0 * a), 1.0, true);
        } else draw_text(ch, vec2(x, wy), ca(ink, 255.0 * a), g_f_stage, 0, color(0, 0, 0, 0), 0.0);
        x += gw + track;
    }

    float64 ky = wy + wh + SH * 0.010;
    float64 bw = SH * 0.09;
    draw_rect_filled(vec2(cx - bw * 0.5, ky), vec2(bw, SH * 0.0025), ca(acc, 235.0 * a), 0.0, 0);
    std::string kick = "ROCKET LEAGUE";
    float64 ks = SH * 0.004;
    float64 kw = 0.0;
    for (int64 i = 0; i < kick.size(); i++) kw += get_text_size(g_f_stage_s, kick.substr(i, 1)).x + (i + 1 < kick.size() ? ks : 0.0);
    float64 kx = cx - kw * 0.5;
    for (int64 i = 0; i < kick.size(); i++) {
        std::string ch = kick.substr(i, 1);
        draw_text(ch, vec2(kx, ky + SH * 0.012), ca(color(150, 146, 160, 255), 200.0 * a), g_f_stage_s, 0, color(0, 0, 0, 0), 0.0);
        kx += get_text_size(g_f_stage_s, ch).x + ks;
    }
}

void od_tick(int64 data) {
    int64 now = get_tickcount64();
    if (g_last_ms == 0) g_last_ms = now;
    g_dt = clamp(static_cast<float64>(now - g_last_ms) / 1000.0, 0.001, 0.1);
    g_last_ms = now;
    vec2 vs = get_view_size();
    g_ui_xf = false;
    SW = vs.x; SH = vs.y;
    if (g_cl_toast.size() > 0) { g_cl_m.lock(); std::string ct = g_cl_toast; g_cl_toast = ""; g_cl_m.unlock(); if (ct.size() > 0) toast(ct); }
    if (g_df_toast.size() > 0) { g_df_m.lock(); std::string ft = g_df_toast; g_df_toast = ""; g_df_m.unlock(); if (ft.size() > 0) toast(ft); }
    if (g_duo_toast.size() > 0) { g_duo_m.lock(); std::string dt = g_duo_toast; g_duo_toast = ""; g_duo_m.unlock(); if (dt.size() > 0) toast(dt); }
    g_us = ui_scale_target();
    if (abs(g_us_fonts - g_us) > 0.001) load_fonts(g_us);
    vec2 mraw = get_mouse_pos();
    g_mp = vec2(mraw.x / g_us, mraw.y / g_us);
    g_time = g_time + g_dt;
    g_click = key_fired(vk::lbutton);
    g_rclick = key_fired(vk::rbutton);
    g_down = key_down(vk::lbutton);
    g_wheel = get_scroll_delta();
    int64 km = static_cast<int64>(gv("k_menu"));
    if (km > 0 && g_bind.size() == 0 && key_fired(km)) g_menu = !g_menu;
    int64 kp = static_cast<int64>(gv("k_panic"));
    if (kp > 0 && g_bind.size() == 0 && key_fired(kp)) { g_panic = !g_panic; toast(g_panic ? "overlay hidden" : "overlay shown"); }
    if (g_menu) g_open = clamp(g_open + g_dt * 7.0, 0.0, 1.0);
    else g_open = clamp(g_open - g_dt * 8.0, 0.0, 1.0);
    set_capture(g_menu);
    int64 t0 = get_tickcount64();
    if (g_attached && !g_panic) {
        try { frame_world(now); } catch (...) { dbg_err = "frame: exception"; }
    }
    if (!g_panic) { try { draw_stage(); } catch (...) { dbg_err = "stage: exception"; } }
    if (!g_panic) { ui_begin(); try { draw_debug(now); } catch (...) { dbg_err = "debug: exception"; } ui_end(); }
    g_draw_ms = g_draw_ms * 0.9 + static_cast<float64>(get_tickcount64() - t0) * 0.1;
    ui_begin();
    if (!g_panic) { draw_watermark(); draw_keybinds(); }
    draw_attach_warning();
    draw_toasts();
    draw_menu();
    ui_end();
}

int64 g_attach_t = 0;
int64 g_ptr_t = 0;
void od_attach(int64 data) {
    int64 now = get_tickcount64();
    if (!g_attached) {
        if (now - g_attach_t < 1500) return;
        g_attach_t = now;
        if (!attach_game()) { g_attach_msg = "waiting for " + PROCESS; return; }
        g_attach_msg = std::format("attached to {} (pid {})", PROCESS, g_pid);
        println("[odyssey] " + g_attach_msg);
        return;
    }
    if (!g_g.alive()) {
        g_attached = false; g_base = 0; g_pc = 0; g_car = 0; g_cam = 0; g_ge = 0;
        g_attach_msg = "game closed, waiting for it to start again";
        return;
    }
    try { fp_service(now); } catch (...) { g_fp_status = "free play lab: exception"; }
    try { clip_service(now); } catch (...) { g_cl_status = "auto clips: exception"; }
    try { hm_service(now); } catch (...) { g_hm_status = "humanizer: exception"; }
    try { as_press(now); } catch (...) {}
    if (now - g_ptr_t < 200) return;
    g_ptr_t = now;
    resolve_ptrs();
    if (S("nn_on")) { try { nn_service(); } catch (...) { g_nn_status = "brain load: exception"; } }
    if (S("mmr_on") || S("live_on") || S("df_on")) { try { mmr_service(now); } catch (...) { g_mmr_status = "mmr: exception"; } }
    try { mx_service(now); } catch (...) { g_mx_status = "misc: exception"; }
    try { mc_service(now); } catch (...) {}
    try { as_service(now); } catch (...) { g_as_status = "auto skip: exception"; }
    try { duo_service(now); } catch (...) { duo_say("duo: exception"); }
    try { st_service(now); } catch (...) { g_in_main_menu = false; }
    try { live_collect(now); } catch (...) {}
    try { df_collect(now); } catch (...) { df_say("duo finder: exception"); }
    if (g_ge != 0 && g_ge != g_ge_pads) {
        g_ge_pads = g_ge;
        try { scan_pads(); } catch (...) { dbg_err = "pad scan: exception"; }
    }
}

int64 main() {
    init_settings();
    cfg_load();
    g_tm_dev = file_read("odpi_dev.txt").size() > 0;
    if (!g_tm_dev) sv("tm_on", 0.0);
    sv("tm_on", 0.0); sv("nn_smooth", 0.0); sv("nn_double", 0.0); sv("nn_breezi", 0.0); sv("nn_sfko", 0.0); sv("nn_mavg", 0.0); sv("nn_tiebreak", 0.0);
    vec2 vs0 = get_view_size();
    SW = vs0.x; SH = vs0.y;
    load_fonts(ui_scale_target());
    load_stage_fonts();
    g_layer = create_layer("odyssey", false, true);
    g_frame = create_frame("odyssey_cap", vec2(0.0, 0.0), vec2(2.0, 2.0), g_layer);
    g_layer.set_visible(false);
    register_routine(reinterpret_cast<int64>(od_tick), 0);
    register_routine(reinterpret_cast<int64>(od_attach), 0);
    register_routine(reinterpret_cast<int64>(bot_routine), 0);
    register_routine(reinterpret_cast<int64>(bs_routine), 0);
    g_bf_routine = register_routine(reinterpret_cast<int64>(brain_fetch_routine), 0);
    register_routine(reinterpret_cast<int64>(live_routine), 0);
    register_routine(reinterpret_cast<int64>(clip_routine), 0);
    register_routine(reinterpret_cast<int64>(hm_routine), 0);
    register_routine(reinterpret_cast<int64>(duo_routine), 0);
    register_routine(reinterpret_cast<int64>(tm_routine), 0);
    register_routine(reinterpret_cast<int64>(df_routine), 0);
    toast("odyssey loaded  |  insert for the menu");
    println("[odyssey] v0.8 loaded - INSERT opens the menu");
    return 1;
}

int64 unload() {
    try { ov_release(); } catch (...) {}
    if (g_attached) { try { mx_restore(); } catch (...) {} try { mc_restore(); } catch (...) {} try { as_restore(); } catch (...) {} try { fp_release(); } catch (...) {} }
    println("[odyssey] unloaded");
    return 0;
}

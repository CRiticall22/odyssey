using namespace render;
using namespace std::filesystem;

const std::string PROCESS  = "RocketLeague.exe";
const std::string CFG_FILE = "odyssey_cfg.cfg";

uint64 RVA_GNAMES   = 0x2476938;
uint64 RVA_GOBJECTS = 0x2476980;
uint64 RVA_GENGINE  = 0x2480230;
const uint64 O_NAME = 0x48;  const uint64 O_CLASS = 0x50;
const uint64 ENG_GAMEPLAYERS = 0x760;
const uint64 LP_ACTOR = 0x78;
const uint64 PC_CAMERA = 0x480;
const uint64 PCTA_CAR = 0xA38;
const uint64 PCTA_VINPUT = 0xA48;
const uint64 PCTA_FLAGS = 0xA6C;
const uint64 PCTA_OVERRIDE = 0xBB0;
const uint64 CAM_POV = 0x43C;
const uint64 RB_STATE = 0x5E0;
const uint64 V_FLAGS = 0x818;
const uint64 V_INPUT = 0x81C;
const uint64 V_PRI = 0x858;
const uint64 V_BOOST = 0x898;
const uint64 CAR_GAMEEVENT = 0xAE8;
const uint64 BOOST_CUR = 0x358;
const uint64 BOOST_UNLIMITED = 0x37C;
const uint64 BOOST_REP = 0x385;
const uint64 PRI_TEAM = 0x2B0;
const uint64 TEAM_INDEX = 0x280;
const uint64 PRI_NAME = 0x288;
const uint64 GE_CARS = 0x350;
const uint64 GE_BALLS = 0x9D0;
const uint64 GE_TIME_LEFT = 0x95C;
const uint64 BALL_RADIUS = 0x8A8;
const uint64 ACT_LOC = 0x90;
const uint64 PAD_DELAY = 0x26C;
const uint64 PAD_REP = 0x2A0;
const uint64 PAD_REP2 = 0x2B0;
const uint64 PAD_AMOUNT = 0x308;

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
    def("eb_on", 0.0); def("eb_team", 0.0); def("eb_names", 1.0); def("eb_text", 1.0); defr("eb_w", 64.0, 30.0, 140.0); defr("eb_z", 130.0, 60.0, 300.0);
    def("hb_on", 0.0); def("hb_team", 0.0); def("hb_gate", 1.0); defr("hb_gate_d", 900.0, 300.0, 1200.0);
    def_col("hb_col", 1.0, 0.35, 0.35, 0.9);
    def("hud_on", 0.0); def("hud_ball", 1.0); def("hud_self", 1.0); def("hud_time", 1.0);
    def("ab_on", 0.0); def("ab_key", 70.0); def("ab_mode", 0.0); def("ab_goal", 1.0); def("ab_dodge", 1.0);
    def("ab_autoboost", 1.0); def("ab_drive", 1.0); def("ab_fast", 1.0); defr("ab_margin", 0.8, 0.5, 0.95); defr("ab_final", 0.22, 0.05, 0.6); defr("ab_turn", 1.0, 0.4, 2.0);
    def("st_on", 0.0); def("st_key", 71.0); def("st_dodge", 1.0);
    def("ad_on", 0.0); def("ad_key", 66.0);
    def("dm_on", 0.0); def("dm_key", 162.0); def("dm_team", 0.0);
    def("sf_on", 0.0); def("sf_key", 88.0); def("sf_right", 0.0); defr("sf_speed", 650.0, 200.0, 1400.0); defr("sf_yaw", 0.25, 0.0, 1.0); defr("sf_roll", 0.6, 0.0, 1.0); def("sf_rsign", 1.0); defr("sf_diag", 1.0, 0.1, 1.0); def("sf_cdr", 0.0);
    def("hf_on", 0.0); def("hf_key", 67.0); def("hf_left", 0.0);
    def("rc_on", 0.0); def("rc_always", 0.0); def("rc_key", 18.0); defr("rc_gain", 1.0, 0.3, 2.5);
    def("wd_on", 0.0); def("wd_key", 5.0); defr("wd_lead", 45.0, 10.0, 120.0);
    def("bt_marker", 1.0);
    def_col("ui_acc", 0.58, 0.47, 1.0, 1.0); def("ui_rainbow", 0.0); def("mmr_on", 0.0); def("mx_dev", 0.0); def("mx_veg", 0.0); def("mx_pig", 0.0); def("stage_on", 1.0); def("live_on", 0.0); def("mc_on", 0.0); def("fp_speed", 0.0); defr("fp_speed_v", 0.4, 0.05, 3.0); def("fp_speed_key", 0.0); def("fp_bgrav", 0.0); defr("fp_bgrav_v", 0.3, -2.0, 5.0); def("fp_cgrav", 0.0); defr("fp_cgrav_v", 0.5, -2.0, 5.0); def("fp_freeze", 0.0); def("fp_freeze_key", 70.0); defr("mc_fov", 125.0, 30.0, 170.0); defr("mc_dist", 320.0, 50.0, 3000.0); defr("mc_height", 110.0, 0.0, 2000.0); defr("mc_angle", -4.0, -89.0, 89.0); def("mmr_tab", 0.0); def("mmr_cars", 0.0); def("ui_scale", -1.0); def("wm_on", 1.0); def("kb_on", 1.0); def("kb_x", 0.8); def("kb_y", 6.0);
    def("nn_on", 0.0); def("nn_key", 86.0); def("nn_toggle", 0.0); def("nn_brain", -1.0); def("nn_mirror", 0.0); def("nn_ghost", 1.0); def("nn_hud", 1.0); def("nn_hold", 1.0); def("nn_celebrate", 1.0); defr("nn_smooth", 0.0, 0.0, 10.0); defr("nn_hold_land", 0.3, 0.2, 1.2); defr("nn_hold_ball", 0.3, 0.1, 1.0); defr("nn_hold_near", 120.0, 50.0, 400.0);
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

const uint64 PCTA_ENGINESHARE = 0xC58;
const uint64 ES_PHYSFRAME = 0x1E8;
const uint64 ES_REPFRAME = 0x1F0;
const uint64 PRI_PING = 0x280;
const uint64 PRI_EXACTPING = 0x2E4;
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
        s.key = (valid_ptr(pri) && S("mmr_on")) ? uid_key(pri + 0x2F8) : "";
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

const uint64 GE_STATE_NAME = 0x388;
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
    g_g.wf32(o, static_cast<float32>(clamp(c.th, -1.0, 1.0)));
    g_g.wf32(o + 4, static_cast<float32>(clamp(c.st, -1.0, 1.0)));
    g_g.wf32(o + 8, static_cast<float32>(clamp(c.pi, -1.0, 1.0)));
    g_g.wf32(o + 12, static_cast<float32>(clamp(c.ya, -1.0, 1.0)));
    g_g.wf32(o + 16, static_cast<float32>(clamp(c.ro, -1.0, 1.0)));
    g_g.wf32(o + 20, static_cast<float32>(clamp(c.df, -1.0, 1.0)));
    g_g.wf32(o + 24, static_cast<float32>(clamp(c.dr, -1.0, 1.0)));
    uint32 bits = 0;
    if (c.hb) bits = bits | 0x1u;
    if (c.jump) bits = bits | 0x2u;
    if (c.boost) bits = bits | 0xCu;
    g_g.wu32(o + 0x1C, bits);
    uint32 f = g_g.ru32(g_pc + PCTA_FLAGS);
    if ((f & 0x4u) == 0) g_g.wu32(g_pc + PCTA_FLAGS, f | 0x4u);
    g_ov_on = true;
}
void ov_release() {
    if (!g_ov_on) return;
    if (valid_ptr(g_pc)) {
        uint64 o = g_pc + PCTA_OVERRIDE;
        for (int64 i = 0; i < 7; i++) g_g.wf32(o + static_cast<uint64>(i) * 4, 0.0f);
        g_g.wu32(o + 0x1C, 0);
        g_g.wu32(g_pc + PCTA_FLAGS, g_g.ru32(g_pc + PCTA_FLAGS) & ~0x4u);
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
    if (mode == 1) return vsub(B, vmul(vnorm(vsub(B, m.p)), BALL_R + 25.0));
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

void aerial_tick(Me& m, int64 kind, int64 now, Ctl& c) {
    c = ctl_user();
    bool to_goal = S("ab_goal");
    int64 mode = kind == 2 ? 2 : static_cast<int64>(gv("ab_mode"));
    if (!bot_predict(now)) { bot_state_set("no ball"); return; }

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
        bool fin = ab_fin || tau < (mode == 1 ? max(0.7, gv("ab_final")) : gv("ab_final") * 0.5);
        V3 tf = dir; V3 tu = m.u;
        if (fin) {
            if (mode == 0) tf = vnorm(vsub(B, m.p));
            else if (mode == 1) { tu = vnorm(vsub(m.p, B)); tf = vsub(a, vmul(tu, vdot(a, tu))); if (vlen(tf) < 0.2) tf = m.f; }
            else { tf = vnorm(vsub(B, m.p)); }
        }
        orient(m, tf, tu, gv("ab_turn"), c);
        float64 face = vdot(m.f, dir);
        g_ab_face = face; g_ab_dlen = vlen(delta); g_ab_need = need;
        bool want = !fin && face > 0.85 && need > 260.0;
        if (fin && mode == 0) want = vdot(m.f, dir) > 0.85 && dl > 60.0;
        if (fin && mode == 1) want = false;
        if (mode == 2) want = face > 0.55 && dl > 35.0 && need > 90.0;
        if (S("ab_autoboost")) c.boost = want || user_boost();
        c.th = 1.0;
        c.jump = false;
        if (mode == 0 && S("ab_dodge") && tau < 0.07 && dist_b < BALL_R + 170.0 && !m.dj && now - ab_jump_t < 1150) start_dodge(m, now);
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

int32 g_ce_state_idx = -1;
bool g_ce_post_goal = false;
int64 g_ce_t0 = 0;
int64 g_ce_variant = 0;
float64 g_ce_dir = 1.0;
int64 g_ce_delay = 0;
bool g_ce_ours = true;
float64 g_ce_last_by = 0.0;
uint64 g_ce_rng = 0x9E3779B97F4A7C15;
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
    }
    g_ce_post_goal = post;
    return post;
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
    if (g_ce_variant == 0) {
        c.th = 1.0; c.st = g_ce_dir; c.hb = true;
        c.boost = std::fmod(t, 0.9) < 0.35;
        return "goal: donuts";
    }
    if (g_ce_variant == 1) {
        float64 ph = std::fmod(t, 2.2);
        if (ph < 0.18) c.jump = true;
        else if (ph > 0.26 && ph < 0.34) c.jump = true;
        if (!m.ground) c.ro = g_ce_dir;
        return "goal: spin";
    }
    float64 ph = std::fmod(t, 1.15);
    c.th = 1.0;
    if (ph < 0.06) c.jump = true;
    else if (ph > 0.14 && ph < 0.22) { c.jump = true; c.pi = -1.0; }
    return "goal: flips";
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
void nn_logits(std::vector<float32>& obs) {
    int64 t0 = perf_time();
    g_nn_m.lock();
    if (g_nn_a.size() < 2048) { g_nn_a.resize(2048); g_nn_b.resize(2048); }
    for (int64 i = 0; i < g_nn_in; i++) g_nn_a[i] = obs[i];
    bool gal = g_nn_kind == "galactus";
    int64 off = 0;
    int64 nl = g_nn_sz.size() - 1;
    for (int64 L = 0; L < nl; L++) {
        int64 nin = g_nn_sz[L]; int64 nout = g_nn_sz[L + 1];
        int64 bo = off + nin * nout;
        for (int64 j = 0; j < nout; j++) g_nn_b[j] = g_nn_w[bo + j];
        int64 n8 = (nout / 8) * 8;
        int64 wb = reinterpret_cast<int64>(&g_nn_w[0]);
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
                for (int64 j = n8; j < nout; j++) g_nn_b[j] = g_nn_b[j] + x0 * g_nn_w[off + i * nout + j] + x1 * g_nn_w[off + (i + 1) * nout + j];
            } else {
                for (int64 j = 0; j < n8; j = j + 8) {
                    int64 jb = j * 4;
                    __m256 y = __m256_load(yb + jb);
                    y = y + v0 * __m256_load(r0 + jb);
                    __m256_store(yb + jb, y);
                }
                for (int64 j = n8; j < nout; j++) g_nn_b[j] = g_nn_b[j] + x0 * g_nn_w[off + i * nout + j];
            }
            i = i + 2;
        }
        off = bo + nout;
        if (L < nl - 1) {
            if (gal) {
                float64 mean = 0.0;
                for (int64 j = 0; j < nout; j++) mean = mean + static_cast<float64>(g_nn_b[j]);
                mean = mean / static_cast<float64>(nout);
                float64 var = 0.0;
                for (int64 j = 0; j < nout; j++) { float64 d = static_cast<float64>(g_nn_b[j]) - mean; var = var + d * d; }
                var = var / static_cast<float64>(nout);
                float64 inv = 1.0 / sqrt(var + 1e-5);
                int64 go = off; int64 beo = off + nout;
                for (int64 j = 0; j < nout; j++) {
                    float64 v = (static_cast<float64>(g_nn_b[j]) - mean) * inv * static_cast<float64>(g_nn_w[go + j]) + static_cast<float64>(g_nn_w[beo + j]);
                    g_nn_a[j] = static_cast<float32>(v > 0.0 ? v : v * 0.01);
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
        if (meta.size() == 0) continue;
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
    if (kind.size() == 0) kind = "indococo";
    bool ok_shape = sz.size() >= 3 && sz[sz.size() - 1] == 90;
    if (kind == "indococo") ok_shape = ok_shape && (sz[0] == 92 || sz[0] == 106);
    else if (kind == "galactus") ok_shape = ok_shape && sz[0] == 258;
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

const uint64 V_DODGE = 0x8A0;
const uint64 V_JUMP = 0x8B0;
const uint64 V_DJUMP = 0x8B8;
const uint64 COMP_ACTIVE = 0x278;
const uint64 COMP_REP_ACTIVE = 0x27D;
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
    bool dodge = comp_active(g_car, V_DODGE);
    bool djump = comp_active(g_car, V_DJUMP);
    bool jumping = comp_active(g_car, V_JUMP);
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
    o.push_back(comp_active(g_car, V_JUMP) ? 1.0f : 0.0f);
    o.push_back(g_nf.has_flipped ? 1.0f : 0.0f);
    o.push_back(g_nf.has_flipped && g_nf.flip_t < 0.65 ? 1.0f : 0.0f);
    o.push_back(g_nf.has_dj ? 1.0f : 0.0f);
    o.push_back(!m.ground && !holding_jump && has_flip ? 1.0f : 0.0f);
    o.push_back(static_cast<float32>(min(g_nf.air_t, 1.25)));
    NnCar me;
    if (!nn_read_car(g_car, true, me)) return false;
    nn_car_obs(o, me);
    uint64 ca = g_g.ru64(g_ge + GE_CARS);
    int32 cn = g_g.r32(g_ge + GE_CARS + 8);
    NnCar opp; bool have = false; float64 bd = 1e18;
    V3 bpos = v3(br.px, br.py, br.pz);
    for (int64 i = 0; i < cn && i < 16; i++) {
        uint64 c = g_g.ru64(ca + static_cast<uint64>(i) * 8);
        if (!valid_ptr(c) || c == g_car) continue;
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

void gal_player(std::vector<float32>& o, NnCar& c, bool inv, V3 bpos, V3 bvel, bool fj) {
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
    o.push_back(0.0f);
    o.push_back(c.jumped ? 1.0f : 0.0f);
}
void gal_empty(std::vector<float32>& o) { for (int64 i = 0; i < 29; i++) o.push_back(0.0f); }

std::vector<float64> g_gal_applied = {0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0};
bool g_gal_self_fj = true;
float64 g_gal_self_boost = 0.0;
bool g_gal_self_ground = true;

bool gal_build_obs(Me& m, std::vector<float32>& o, float64 dt) {
    o.clear();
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
    if (!nn_read_car(g_car, true, me)) return false;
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
    gal_player(o, me, inv, bpos, bvel, self_fj);
    uint64 ca = g_g.ru64(g_ge + GE_CARS);
    int32 cn = g_g.r32(g_ge + GE_CARS + 8);
    std::vector<NnCar> mates; std::vector<NnCar> opps;
    std::vector<float64> md; std::vector<float64> od;
    std::vector<bool> mfj; std::vector<bool> ofj;
    for (int64 i = 0; i < cn && i < 16; i++) {
        uint64 c = g_g.ru64(ca + static_cast<uint64>(i) * 8);
        if (!valid_ptr(c) || c == g_car) continue;
        NnCar t;
        if (!nn_read_car(c, false, t)) continue;
        gal_air_update(c, t.ground, dt);
        bool fj = gal_has_flip_or_jump(t, g_gal_air[c], comp_active(c, V_DODGE));
        float64 d = vlen(vsub(t.p, bpos));
        if (car_team(c) == team) { mates.push_back(t); md.push_back(d); mfj.push_back(fj); }
        else { opps.push_back(t); od.push_back(d); ofj.push_back(fj); }
    }
    g_nn_opp = std::format("{} teammate(s), {} opponent(s)", mates.size(), opps.size());
    if (opps.size() == 0) {
        NnCar g;
        float64 gy = team == 1 ? -5000.0 : 5000.0;
        g.p = gv("nn_ghost") > 0.5 ? v3(-3800.0, gy * 0.2, 17.0) : v3(0.0, gy, 17.0);
        g.v = v3(0.0, 0.0, 0.0); g.w = v3(0.0, 0.0, 0.0);
        g.f = v3(0.0, team == 1 ? 1.0 : -1.0, 0.0); g.u = v3(0.0, 0.0, 1.0);
        g.r = v3(team == 1 ? -1.0 : 1.0, 0.0, 0.0);
        g.boost = 33.0; g.ground = true; g.boosting = false; g.sonic = false; g.jumped = false; g.dj = false;
        opps.push_back(g); od.push_back(0.0); ofj.push_back(true);
        g_nn_opp = std::format("{} teammate(s), ghost opponent", mates.size());
    }
    for (int64 s = 0; s < 2; s++) {
        int64 bi = -1;
        for (int64 i = 0; i < mates.size(); i++) if (md[i] >= 0.0 && (bi < 0 || md[i] < md[bi])) bi = i;
        if (bi >= 0) { gal_player(o, mates[bi], inv, bpos, bvel, mfj[bi]); md[bi] = -1.0; } else gal_empty(o);
    }
    for (int64 s = 0; s < 3; s++) {
        int64 bi = -1;
        for (int64 i = 0; i < opps.size(); i++) if (od[i] >= 0.0 && (bi < 0 || od[i] < od[bi])) bi = i;
        if (bi >= 0) { gal_player(o, opps[bi], inv, bpos, bvel, ofj[bi]); od[bi] = -1.0; } else gal_empty(o);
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
std::string nn_tick(Me& m, int64 now, Ctl& c) {
    c = ctl0();
    if (!g_nn_ready) return g_nn_busy ? "autopilot: loading brain" : "autopilot: no brain loaded";
    if (g_lut.size() != 720) nn_build_lut();
    bool gal = g_nn_kind == "galactus";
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
            nn_logits(o);
            std::vector<bool> mk = gal_mask(g_gal_self_ground, g_gal_self_boost, g_gal_self_fj);
            bool landing_soon = !g_gal_self_ground && nn_roll_release(o, gv("nn_hold_land"), 0.0) == "landing";
            bool low = !g_gal_self_ground && gal_near_surface(o, gv("nn_hold_near"));
            std::string why_ball = g_gal_self_ground ? "" : nn_roll_release(o, gv("nn_hold_land"), gv("nn_hold_ball"));
            g_nn_near_ball = why_ball == "reset" || why_ball == "ball";
            int64 act = nn_argmax_roll(mk, g_gal_self_ground, g_gal_applied[4], (landing_soon || low || g_nn_near_ball) ? 0.0 : 0.25);
            if (S("nn_hold")) act = nn_hold_roll(o, mk, act, g_gal_applied[4], gv("nn_hold_land"), gv("nn_hold_ball"));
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
    c.df = -c.pi; c.dr = c.ya != 0.0 ? c.ya : c.ro;
    return std::format("autopilot {}  #{}  {:.1f} ms", g_nn_loaded, g_nn_action, g_nn_ms);
}

const uint64 OGS_PLAYLISTS = 0xC0;
const uint64 PSC_PLAYERS = 0x60;
const uint64 PRI_UNIQUEID = 0x2F8;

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
    int64 idx = static_cast<int64>(gv("nn_brain"));
    if (idx < 0) {
        idx = 0;
        for (int64 i = 0; i < g_nn_list.size(); i++) if (g_nn_list[i] == "st25") idx = i;
        for (int64 i = 0; i < g_nn_list.size(); i++) if (g_nn_list[i] == "galactus") idx = i;
        for (int64 i = 0; i < g_nn_list.size(); i++) if (g_nn_list[i] == "OD_Plus") idx = i;
    }
    idx = clamp(idx, static_cast<int64>(0), static_cast<int64>(g_nn_list.size() - 1));
    std::string want = g_nn_list[idx];
    if (g_nn_loaded == want && g_nn_ready) return;
    if (g_nn_failed == want) return;
    if (!nn_load(want)) { g_nn_failed = want; g_nn_status = "failed " + want + ": " + g_nn_status; }
    else g_nn_failed = "";
}

std::string BRAIN_URL = "https://raw.githubusercontent.com/CRiticall22/odyssey/main/brains/OD_Plus/";
const std::string BRAIN_DIR = "brains/OD_Plus";
std::vector<std::string> g_bf_files = {"w00.bin", "w01.bin", "w02.bin", "w03.bin", "w04.bin", "w05.bin", "meta.txt"};
std::vector<int64> g_bf_size = {4194304, 4194304, 4194304, 4194304, 4194304, 1499496, 277};
std::vector<std::string> g_bf_hash = {"75fe759451acc7ba", "4567574ebed64e6f", "f4a925159e3de36d", "782231c3b542a248", "1e893ee5d751f29d", "c7cb99dab32ad337", "bf1d1d68e2f37dc1"};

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
    return file_size(BRAIN_DIR + "/" + g_bf_files[i]) == g_bf_size[i];
}

bool bf_complete() {
    for (int64 i = 0; i < g_bf_files.size(); i++) if (!bf_have(i)) return false;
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
    create_directories(BRAIN_DIR);
    if (!file_write_bytes(BRAIN_DIR + "/" + name, v)) return "could not write " + BRAIN_DIR + "/" + name;
    return "";
}

bool bf_fetch_all() {
    for (int64 i = 0; i < g_bf_files.size(); i++) {
        if (bf_have(i)) continue;
        g_bf_status = std::format("downloading OD_Plus brain  {}/{}", i + 1, g_bf_files.size());
        std::string err = bf_get(i);
        if (err.size() > 0) { g_bf_status = "brain download failed: " + err + ". Retrying in 30 s."; return false; }
    }
    return true;
}

void brain_fetch_routine(int64 data) {
    if (g_bf_done) { sleep_us(500000); return; }
    int64 now = get_tickcount64();
    if (now < g_bf_retry_t) { sleep_us(200000); return; }
    bool ok = false;
    try { ok = bf_complete() || bf_fetch_all(); } catch (...) { g_bf_status = "brain download failed: exception. Retrying in 30 s."; }
    if (!ok) { g_bf_retry_t = now + 30000; return; }
    g_bf_status = "";
    nn_scan_brains();
    g_nn_failed = "";
    println("[odyssey] OD_Plus brain ready");
    g_bf_done = true;
}

const std::string GATE_URL = "https://odyssey-live.odyssey-live-worker.workers.dev/access?user=";
const std::string DISCORD_INVITE = "discord.gg/97FwtHwaJr";
int64 g_gate = 0;
int64 g_gate_t = -1000000;
std::string g_gate_user = "";

bool gate_ok() { return g_gate == 1; }

void gate_routine(int64 data) {
    sleep_us(300000);
    int64 now = get_tickcount64();
    int64 every = g_gate == 1 ? 300000 : 10000;
    if (now - g_gate_t < every) return;
    g_gate_t = now;
    std::string u = get_username();
    if (u.size() == 0) return;
    g_gate_user = u;
    std::string q = "";
    for (int64 i = 0; i < u.size(); i++) {
        int64 c = static_cast<int64>(u[i]) & 0xFF;
        bool safe = (c >= 48 && c <= 57) || (c >= 65 && c <= 90) || (c >= 97 && c <= 122) || c == 45 || c == 46 || c == 95;
        q += safe ? chr(c) : std::format("%{:02X}", c);
    }
    http_response_t r = http_get(GATE_URL + q, 6000);
    if (r.status == 0 || !r.ok()) { if (g_gate != 1) g_gate = 3; return; }
    bool ok = r.body.find("\"ok\":true") >= 0;
    if (ok && g_gate != 1) println("[odyssey] access verified for " + u);
    g_gate = ok ? 1 : 2;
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
    if (g_mx_table >= g_g.r32(g_mx_store + 0x78)) return 0;
    uint64 T = g_g.ru64(g_mx_store + 0x70) + static_cast<uint64>(g_mx_table) * 0x80;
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
        int32 nt = g_g.r32(o + 0x78);
        if (nt <= 0 || nt > 2000) continue;
        uint64 tb = g_g.ru64(o + 0x70);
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
    if (cur != on) g_g.wu32(a + 4, on ? (v | 1) : (v & 0xFFFFFFFE));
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

const uint64 CAM_LIMITS = 0x6f0;
const uint64 CAM_SETTINGS_ACTOR = 0x7d8;
const uint64 CSA_PROFILE = 0x278;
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
    if (valid_ptr(g_mc_cam) && valid_ptr(g_mc_csa) && g_g.ru64(g_mc_cam + CAM_SETTINGS_ACTOR) == g_mc_csa) {
        for (int64 i = 0; i < 4; i++) {
            g_g.wf32(g_mc_csa + CSA_PROFILE + MC_VAL[i], static_cast<float32>(g_mc_orig_val[i]));
            g_g.wf32(g_mc_cam + MC_LIM[i], static_cast<float32>(g_mc_orig_lo[i]));
            g_g.wf32(g_mc_cam + MC_LIM[i] + 4, static_cast<float32>(g_mc_orig_hi[i]));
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
    uint64 csa = g_g.ru64(cam + CAM_SETTINGS_ACTOR);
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
        g_g.wf32(cam + MC_LIM[i], static_cast<float32>(MC_WIDE_LO[i]));
        g_g.wf32(cam + MC_LIM[i] + 4, static_cast<float32>(MC_WIDE_HI[i]));
        float64 want = clamp(gv(MC_KEY[i]), MC_WIDE_LO[i], MC_WIDE_HI[i]);
        if (abs(g_g.rf32(csa + CSA_PROFILE + MC_VAL[i]) - want) > 0.01) g_g.wf32(csa + CSA_PROFILE + MC_VAL[i], static_cast<float32>(want));
    }
}

const uint64 ACT_WORLDINFO = 0x130;
const uint64 WI_TIMEDIL = 0x548;
const uint64 WI_FLAGS = 0x3e8;
const uint32 WI_PLAYERSONLY = 0x200;
const uint64 WI_NETMODE = 0x5d8;
const uint64 PAWN_GRAVSCALE = 0x518;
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
        if (g_fp_speed_set) g_g.wf32(g_fp_wi + WI_TIMEDIL, 1.0f);
        if (g_fp_frozen) g_g.wu32(g_fp_wi + WI_FLAGS, g_g.ru32(g_fp_wi + WI_FLAGS) & ~WI_PLAYERSONLY);
    }
    if (g_fp_bg_set && valid_ptr(g_fp_ball)) g_g.wf32(g_fp_ball + PAWN_GRAVSCALE, 1.0f);
    if (g_fp_cg_set && valid_ptr(g_fp_car)) g_g.wf32(g_fp_car + PAWN_GRAVSCALE, 1.0f);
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
        if (abs(g_g.rf32(wi + WI_TIMEDIL) - sp) > 0.001) g_g.wf32(wi + WI_TIMEDIL, sp);
        g_fp_speed_set = true;
    } else if (g_fp_speed_set) { g_g.wf32(wi + WI_TIMEDIL, 1.0f); g_fp_speed_set = false; }

    if (S("fp_bgrav") && valid_ptr(ball)) {
        float32 g = static_cast<float32>(clamp(gv("fp_bgrav_v"), -2.0, 5.0));
        if (abs(g_g.rf32(ball + PAWN_GRAVSCALE) - g) > 0.001) g_g.wf32(ball + PAWN_GRAVSCALE, g);
        g_fp_bg_set = true;
    } else if (g_fp_bg_set) { if (valid_ptr(ball)) g_g.wf32(ball + PAWN_GRAVSCALE, 1.0f); g_fp_bg_set = false; }

    if (S("fp_cgrav")) {
        float32 g = static_cast<float32>(clamp(gv("fp_cgrav_v"), -2.0, 5.0));
        if (abs(g_g.rf32(g_car + PAWN_GRAVSCALE) - g) > 0.001) g_g.wf32(g_car + PAWN_GRAVSCALE, g);
        g_fp_cg_set = true;
    } else if (g_fp_cg_set) { g_g.wf32(g_car + PAWN_GRAVSCALE, 1.0f); g_fp_cg_set = false; }

    if (S("fp_freeze")) {
        if (edge) g_fp_freeze_on = !g_fp_freeze_on;
    } else g_fp_freeze_on = false;
    uint32 fl = g_g.ru32(wi + WI_FLAGS);
    bool is_frozen = (fl & WI_PLAYERSONLY) != 0;
    if (g_fp_freeze_on && !is_frozen) { g_g.wu32(wi + WI_FLAGS, fl | WI_PLAYERSONLY); g_fp_frozen = true; }
    if (!g_fp_freeze_on && g_fp_frozen) { g_g.wu32(wi + WI_FLAGS, fl & ~WI_PLAYERSONLY); g_fp_frozen = false; }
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
    int32 nt = g_g.r32(g_mx_store + 0x78);
    uint64 tb = g_g.ru64(g_mx_store + 0x70);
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

void bot_frame() {
    if (!g_attached || !valid_ptr(g_car) || !valid_ptr(g_pc)) { g_bot_active = false; g_ov_on = false; g_bt_on = false; return; }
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
    nn_track(m, now, g_ov_on ? g_nn_prev[7] > 0.5 : user_hb());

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
    } else if (k_nn && S("nn_celebrate") && celebrate_active(m, now)) {
        st = celebrate_tick(m, now, c);
        kind = 41;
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
    if (kind > 2) ab_reset();
    if (kind != 40) { g_nn_action = -1; g_nn_dec_tick = -1; g_gal_pending = -1; g_gal_last_tick = -1; for (int64 k = 0; k < 8; k++) g_gal_applied[k] = 0.0; }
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
    ov_write(c);
    g_bot_active = true;
    bot_state_set(st);
}

void bot_routine(int64 data) {
    if (!gate_ok()) {
        if (g_bot_active) { ov_release(); g_bot_active = false; }
        sleep_us(20000);
        return;
    }
    int64 t0 = now_ms();
    while (now_ms() - t0 < 12) {
        try { bot_frame(); } catch (...) { dbg_err = "bot: exception"; }
        sleep_us(300);
    }
}

int64 g_attach_problem = 0;
int64 g_noeng_since = 0;
std::string g_rva_msg = "";
int64 g_rva_scan_t = -100000;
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
    for (int64 o = 0; o + 8 <= static_cast<int64>(d_size) && f_eng == 0; o += 8) if (buf_u64(buf, o) == eng) f_eng = d_rva + static_cast<uint64>(o);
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
    if (!rva_check(b)) {
        int64 now = get_tickcount64();
        if (now - g_rva_scan_t < 8000) { g_attach_problem = 4; return false; }
        g_rva_scan_t = now;
        if (!rva_scan(b)) { g_attach_problem = 4; println("[odyssey] offset scan: " + g_rva_msg); return false; }
    }
    g_attach_problem = 0; g_noeng_since = 0;
    g_base = b;
    g_pid = g_g.pid();
    g_attached = true;
    return true;
}
void resolve_ptrs() {
    uint64 eng = g_g.ru64(g_base + RVA_GENGINE);
    if (!valid_ptr(eng)) { if (g_noeng_since == 0) g_noeng_since = get_tickcount64(); else if (get_tickcount64() - g_noeng_since > 8000) g_attach_problem = 3; }
    else { g_noeng_since = 0; if (g_attach_problem == 3) g_attach_problem = 0; }
    uint64 lp = valid_ptr(eng) ? g_g.ru64(g_g.ru64(eng + ENG_GAMEPLAYERS)) : 0;
    uint64 pc = valid_ptr(lp) ? g_g.ru64(lp + LP_ACTOR) : 0;
    uint64 car = 0; uint64 cam = 0; uint64 ge = 0;
    if (valid_ptr(pc)) {
        cam = g_g.ru64(pc + PC_CAMERA);
        uint64 cls = g_g.ru64(pc + O_CLASS);
        if (valid_ptr(cls) && g_g.r32(cls + 0x90) >= 0xF38) {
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
    int32 nt = g_g.r32(g_mx_store + 0x78);
    uint64 tb = g_g.ru64(g_mx_store + 0x70);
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

void live_collect(int64 now) {
    if (now - g_live_collect_t < 1000) return;
    g_live_collect_t = now;
    std::string user = get_username();
    if (!S("live_on") || user.size() == 0) { g_live_m.lock(); g_live_payload = ""; g_live_state = ""; g_live_m.unlock(); return; }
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
                if (valid_ptr(pri) && mmr_lookup(uid_key(pri + 0x2F8), pl, me)) { mmr = static_cast<int64>(mmr_value(me) + 0.5); rank = rank_short(me.tier, me.div); }
            }
            extra = std::format(",\"playlist\":{},\"ranked\":{},\"bots\":{},\"my\":{},\"opp\":{},\"time\":{},\"ot\":{},\"size\":{},\"mmr\":{},\"rank\":{},\"auto\":{}",
                json_str(ds_str(ge, 0, "PlaylistName")), ranked ? "true" : "false", ds_bool(ge, 0, "bIsBotMatch") ? "true" : "false",
                team == 1 ? s1 : s0, team == 1 ? s0 : s1, ds_int(ge, 0, "TimeRemaining"), ds_bool(ge, 0, "bOverTime") ? "true" : "false",
                maxp / 2, mmr, json_str(rank), (g_bot_active && g_last_kind == 40) ? "true" : "false");
        }
    }
    std::string p = std::format("{{\"v\":{},\"user\":{},\"state\":{}{}}}", json_str(LIVE_VERSION), json_str(user), json_str(state), extra);
    g_live_m.lock(); g_live_payload = p; g_live_state = state; g_live_m.unlock();
}

void live_routine(int64 data) {
    sleep_us(200000);
    if (LIVE_URL.size() == 0) return;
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
    std::string s = "autopilot  |  " + g_nn_loaded + std::format("  |  {:.1f} ms", g_nn_ms);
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
            std::vector<std::string> mo = {"Normal", "Flip reset"};
            int64 m = ui_seg("Final orientation", "ab_mode_seg", mo, static_cast<int64>(gv("ab_mode")));
            sv("ab_mode", static_cast<float64>(m));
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
    std::vector<std::string> mtabs = {"Menus", "Camera", "Free play", "Discord"};
    g_mx_tab = ui_seg("", "mx_tabs", mtabs, g_mx_tab);
    if (g_mx_tab == 0) {
        ui_check("Psyonix dev tab", "mx_dev", "Unlocks the hidden DEV tab in Rocket League's own Settings menu. Psyonix ships it switched off.");
        ui_check("Veggie rank icons", "mx_veg", "Rocket League's April Fools rank icons on the competitive playlists.");
        ui_check("Odyssey stage", "stage_on", "Odyssey's own backdrop on the main menu: stage lighting, wordmark and orbit.");
        ui_check("Pigeon playlist art", "mx_pig", "Rocket League's April Fools art on the playlist cards.");
        if (g_mx_status.size() > 0) ui_note(g_mx_status, g_mx_status.find("active") >= 0 ? M_ACC : M_WARN);
    } else if (g_mx_tab == 1) {
        if (ui_check("Uncapped camera", "mc_on", "Pushes Rocket League's own camera past the settings limits (FOV caps at 110 in game).")) {
            ind_begin();
            ui_slider("Field of view", "mc_fov", 60.0, 170.0, 1.0, "", "");
            ui_slider("Distance", "mc_dist", 100.0, 1500.0, 10.0, "", "");
            ui_slider("Height", "mc_height", 40.0, 800.0, 10.0, "", "");
            ui_slider("Angle", "mc_angle", -45.0, 20.0, 1.0, "", "");
            ind_end();
        }
    } else if (g_mx_tab == 3) {
        ui_check("Share my live match", "live_on", "Shows your current match in the Odyssey Discord (#live-matches). Off unless you turn it on.");
        ui_note("Sends: your Perception name, playlist, score, time left, your rank + MMR, autopilot on/off. Nothing else.", M_DIM);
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
    ui_kv("Brain", g_nn_ready ? g_nn_loaded : "-", g_nn_ready ? M_TEXT : M_WARN);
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
    end_card();
    begin_card("Brains", 1);
    if (g_bf_status.size() > 0) ui_note(g_bf_status, g_bf_status.find("failed") >= 0 ? M_WARN : M_DIM);
    else if (g_nn_list.size() == 0) ui_note("No brains found in rl/brains. Convert a checkpoint with tools/bpk2brain.py.", M_WARN);
    int64 cur = static_cast<int64>(gv("nn_brain"));
    if (cur < 0) { for (int64 i = 0; i < g_nn_list.size(); i++) if (g_nn_list[i] == g_nn_loaded) cur = i; }
    for (int64 i = 0; i < g_nn_list.size(); i++) {
        std::string note = i < g_nn_notes.size() ? g_nn_notes[i] : "";
        if (ui_pick_row(g_nn_list[i], "", i == cur, g_nn_ready && g_nn_loaded == g_nn_list[i])) {
            sv("nn_brain", static_cast<float64>(i));
            toast("brain: " + g_nn_list[i] + " (loading)");
        }
    }
    if (g_nn_status.find("ready") < 0 && g_nn_status.find("loading") < 0) ui_note(g_nn_status, M_WARN);
    if (ui_button("Rescan folder", g_cx, g_cw, false)) { g_nn_list.clear(); g_nn_failed = ""; toast("rescanning brains"); }
    g_cy = g_cy + 38.0;
    end_card();
    begin_card("Advanced", 1);
    std::vector<std::string> gh = {"Ghost in corner", "Ghost in net"};
    int64 gi = ui_seg("No opponent (freeplay)", "nn_ghost_seg", gh, gb("nn_ghost") ? 0 : 1);
    sv("nn_ghost", gi == 0 ? 1.0 : 0.0);
    ui_check("Mirror X", "nn_mirror", "Debug only: flips the field left / right in what the bot sees.");
    ui_slider("Smooth air steering", "nn_smooth", 0.0, 10.0, 0.5, " ticks", "In the air, pitch and yaw glide toward the brain's choice instead of snapping, so it twitches less. Off by default: in 2v2 sim tests it cost about half the flip resets and a lot of strength (35% of goals vs 55% without). 0 = off.");
    ui_check("Celebrate goals", "nn_celebrate", "After a goal it stops chasing the ball: celebrates when your team scores (donuts, spins, flips), coasts when you concede.");
    if (ui_check("Human air roll (hold)", "nn_hold", "Holds air roll in one direction through the aerial like a player holding the air-roll button, steering on top. Lets go before landing (floor, walls, ceiling), when the ball is under its wheels for a flip reset, and just before a touch or musty. Tested even with plain OD_Plus (44.7% vs 43.3% of goals against stock galactus, 4 hours of sim games).")) {
        ind_begin();
        ui_slider("Let go before landing", "nn_hold_land", 0.2, 1.2, 0.05, " s", "Stops rolling this long before it touches the floor, a wall or the ceiling, to land on its wheels. 0.3 = more roll (default); 0.6 = stronger (46% vs 37% of goals against stock galactus in testing).");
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
void draw_gate_lock() {
    std::string a = "odyssey: checking access...";
    std::string b = "one moment";
    if (g_gate == 2) {
        a = "odyssey is locked: verify in our Discord first";
        b = "join " + DISCORD_INVITE + "  >  #verify  >  /verify " + (g_gate_user.size() > 0 ? g_gate_user : "<your perception name>") + "   (unlocks within 10 s)";
    } else if (g_gate == 3) {
        a = "odyssey can't reach the access server";
        b = "allow network access for odyssey in Perception, retrying every 10 s";
    }
    float64 w = max(tfw(a, g_f_semi), tfw(b, g_f_small)) + 28.0;
    float64 x = (SW / g_us - w) * 0.5; float64 y = 60.0;
    od_panel(x, y, w, 48.0, 1.0);
    acc_bar(x, y, 2.0, 48.0, 1.0);
    tf(a, x + 14.0, y + 7.0, g_gate == 0 ? M_SUB : M_WARN, g_f_semi);
    tf(b, x + 14.0, y + 26.0, M_SUB, g_f_small);
}
void draw_watermark() {
    if (!S("wm_on")) return;
    std::string st = g_attached ? (valid_ptr(g_ge) ? "in match" : "menu") : "no game";
    std::string s = "odyssey  |  rl " + st;
    if (g_nn_ready) s += "  |  " + g_nn_loaded;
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
    rr(wx - 6.0, wy - 6.0 + 4.0, W + 12.0, H + 12.0, color(0, 0, 0, 60), 0.0);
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
    draw_enemy_boost();
    draw_bot_target();
    ui_begin();
    g_left_y = S("wm_on") ? 44.0 : 12.0;
    draw_rotation_banner();
    draw_mmr_board();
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
    g_f_stage = font_or(load_font("C:/Windows/Fonts/bahnschrift.ttf", SH * 0.085));
    g_f_stage_s = font_or(load_font("C:/Windows/Fonts/seguisb.ttf", SH * 0.0135));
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

    std::vector<color> top = {ca(blk, 235.0 * a), ca(blk, 150.0 * a), ca(blk, 0.0)};
    draw_gradient_rect(vec2(0.0, 0.0), vec2(SW, SH * 0.42), top, 0.0, false);
    float64 pulse = 0.5 + 0.5 * sin(t * 0.9);
    std::vector<color> wash = {ca(acc, (38.0 + 18.0 * pulse) * a), ca(acc, 0.0)};
    draw_gradient_rect(vec2(0.0, 0.0), vec2(SW, SH * 0.30), wash, 0.0, false);
    std::vector<color> bot = {ca(blk, 0.0), ca(blk, 170.0 * a)};
    draw_gradient_rect(vec2(0.0, SH * 0.86), vec2(SW, SH * 0.14), bot, 0.0, false);

    for (int64 i = 0; i < 48; i++) {
        float64 fi = static_cast<float64>(i);
        float64 sp = 0.015 + hash01(fi + 3.1) * 0.035;
        float64 ph = hash01(fi + 7.7) + t * sp;
        ph = ph - floor(ph);
        float64 x = hash01(fi) * SW + sin(t * 0.4 + fi) * SH * 0.01;
        float64 y = SH * (0.40 - ph * 0.42);
        float64 r = SH * (0.0012 + hash01(fi + 1.3) * 0.0022);
        float64 fa = sin(ph * 3.14159);
        draw_circle(vec2(x, y), r, ca(acc, 150.0 * fa * a), 1.0, true);
    }

    std::string word = "ODYSSEY";
    float64 track = SH * 0.022;
    float64 tw = 0.0;
    for (int64 i = 0; i < word.size(); i++) tw += get_text_size(g_f_stage, word.substr(i, 1)).x + (i + 1 < word.size() ? track : 0.0);
    float64 cx = SW * 0.5;
    float64 wy = SH * 0.045;
    float64 x = cx - tw * 0.5 + SH * 0.06;
    for (int64 i = 0; i < word.size(); i++) {
        std::string ch = word.substr(i, 1);
        draw_text(ch, vec2(x + 2.0, wy + 3.0), ca(blk, 160.0 * a), g_f_stage, 0, color(0, 0, 0, 0), 0.0);
        draw_text(ch, vec2(x, wy), ca(ink, 235.0 * a), g_f_stage, 0, color(0, 0, 0, 0), 0.0);
        x += get_text_size(g_f_stage, ch).x + track;
    }
    float64 wh = get_text_size(g_f_stage, word).y;

    float64 rx = cx - tw * 0.5 - SH * 0.025;
    float64 ry = wy + wh * 0.52;
    float64 rr_ = wh * 0.42;
    float64 rot = t * 22.0;
    draw_arc(vec2(rx, ry), vec2(rr_, rr_), rot + 30.0, 300.0, ca(ink, 235.0 * a), SH * 0.0075, false);
    float64 ga = (rot + 15.0) * 3.14159 / 180.0;
    for (int64 i = 0; i < 6; i++) {
        float64 k = static_cast<float64>(i) / 5.0;
        float64 d = rr_ * (0.15 + k * 1.55);
        float64 px = rx + cos(ga) * d + sin(ga) * rr_ * 0.25 * (1.0 - k);
        float64 py = ry + sin(ga) * d - cos(ga) * rr_ * 0.25 * (1.0 - k);
        draw_circle(vec2(px, py), SH * (0.0018 + 0.0028 * k), ca(acc, 230.0 * a), 1.0, true);
    }
    float64 bx = rx + cos(ga) * rr_ * 1.95;
    float64 by = ry + sin(ga) * rr_ * 1.95;
    draw_circle(vec2(bx, by), SH * 0.0125, ca(acc, 120.0 * a * (0.6 + 0.4 * pulse)), 1.0, true);
    draw_circle(vec2(bx, by), SH * 0.0085, ca(acc, 255.0 * a), 1.0, true);

    std::string kick = "ROCKET LEAGUE   /   PERCEPTION";
    float64 kw = get_text_size(g_f_stage_s, kick).x;
    float64 ky = wy + wh + SH * 0.008;
    draw_rect_filled(vec2(cx, ky), vec2(SH * 0.06, SH * 0.003), ca(acc, 255.0 * a), 0.0, 0);
    draw_text(kick, vec2(cx - kw * 0.5 + SH * 0.03, ky + SH * 0.009), ca(color(170, 166, 180, 255), 220.0 * a), g_f_stage_s, 0, color(0, 0, 0, 0), 0.0);
}

void od_tick(int64 data) {
    int64 now = get_tickcount64();
    if (g_last_ms == 0) g_last_ms = now;
    g_dt = clamp(static_cast<float64>(now - g_last_ms) / 1000.0, 0.001, 0.1);
    g_last_ms = now;
    vec2 vs = get_view_size();
    g_ui_xf = false;
    SW = vs.x; SH = vs.y;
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
    bool unlocked = gate_ok();
    if (!unlocked) g_menu = false;
    if (g_attached && !g_panic && unlocked) {
        try { frame_world(now); } catch (...) { dbg_err = "frame: exception"; }
    }
    if (!g_panic && unlocked) { try { draw_stage(); } catch (...) { dbg_err = "stage: exception"; } }
    if (!g_panic && unlocked) { ui_begin(); try { draw_debug(now); } catch (...) { dbg_err = "debug: exception"; } ui_end(); }
    g_draw_ms = g_draw_ms * 0.9 + static_cast<float64>(get_tickcount64() - t0) * 0.1;
    ui_begin();
    if (!g_panic) { draw_watermark(); if (unlocked) draw_keybinds(); }
    if (unlocked) draw_attach_warning(); else draw_gate_lock();
    draw_toasts();
    if (unlocked) draw_menu();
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
    if (!gate_ok()) return;
    try { fp_service(now); } catch (...) { g_fp_status = "free play lab: exception"; }
    if (now - g_ptr_t < 200) return;
    g_ptr_t = now;
    resolve_ptrs();
    if (S("nn_on")) { try { nn_service(); } catch (...) { g_nn_status = "brain load: exception"; } }
    if (S("mmr_on")) { try { mmr_service(now); } catch (...) { g_mmr_status = "mmr: exception"; } }
    try { mx_service(now); } catch (...) { g_mx_status = "misc: exception"; }
    try { mc_service(now); } catch (...) {}
    try { st_service(now); } catch (...) { g_in_main_menu = false; }
    try { live_collect(now); } catch (...) {}
    if (g_ge != 0 && g_ge != g_ge_pads) {
        g_ge_pads = g_ge;
        try { scan_pads(); } catch (...) { dbg_err = "pad scan: exception"; }
    }
}

int64 main() {
    init_settings();
    cfg_load();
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
    g_bf_routine = register_routine(reinterpret_cast<int64>(brain_fetch_routine), 0);
    register_routine(reinterpret_cast<int64>(live_routine), 0);
    register_routine(reinterpret_cast<int64>(gate_routine), 0);
    toast("odyssey loaded  |  insert for the menu");
    println("[odyssey] v0.8 loaded - INSERT opens the menu");
    return 1;
}

int64 unload() {
    try { ov_release(); } catch (...) {}
    if (g_attached) { try { mx_restore(); } catch (...) {} try { mc_restore(); } catch (...) {} try { fp_release(); } catch (...) {} }
    println("[odyssey] unloaded");
    return 0;
}

/* SPDX-License-Identifier: GPL-2.0 */
/* Host types for W4-147 P2P PS HALMAC offload L2 harness. */

#ifndef HOST_HAL_COM_P2P_PS_TYPES_H
#define HOST_HAL_COM_P2P_PS_TYPES_H

#include <stdint.h>

typedef uint8_t u8;
typedef uint16_t u16;
typedef uint32_t u32;

enum P2P_PS_STATE {
	P2P_PS_DISABLE = 0,
	P2P_PS_ENABLE = 1,
	P2P_PS_SCAN = 2,
	P2P_PS_SCAN_DONE = 3,
};

enum P2P_ROLE {
	P2P_ROLE_DEVICE = 1,
	P2P_ROLE_CLIENT = 2,
	P2P_ROLE_GO = 3,
};

typedef struct hal_p2p_ps_para {
	u8 offload_en : 1;
	u8 role : 1;
	u8 ctwindow_en : 1;
	u8 noa_en : 1;
	u8 noa_sel : 1;
	u8 all_sta_sleep : 1;
	u8 discovery : 1;
	u8 disable_close_rf : 1;
	u8 p2p_port_id;
	u8 p2p_group;
	u8 p2p_macid;

	u8 ctwindow_length;
	u8 rsvd3;
	u8 rsvd4;
	u8 rsvd5;

	u32 noa_duration_para;
	u32 noa_interval_para;
	u32 noa_start_time_para;
	u32 noa_count_para;
} HAL_P2P_PS_PARA, *PHAL_P2P_PS_PARA;

struct _adapter;

void rtw_set_p2p_ps_offload_cmd(struct _adapter *adapter, u8 p2p_ps_state);

#define WIFI_ASOC_STATE 0x00000001
#define ETH_ALEN 6
#define WLAN_BSSID_EX_MAC_LEN ETH_ALEN

struct host_sta_cmn {
	u8 mac_id;
};

struct host_sta_info {
	struct host_sta_cmn cmn;
};

struct host_sta_priv {
	struct host_sta_info *psta;
	u8 has_sta;
};

struct host_mlme_network {
	u8 MacAddress[WLAN_BSSID_EX_MAC_LEN];
};

struct host_mlme_ext_info {
	struct host_mlme_network network;
};

struct host_mlme_ext_priv {
	struct host_mlme_ext_info mlmext_info;
};

struct host_wdinfo {
	u8 ctwindow;
	u8 opp_ps;
	u8 noa_num;
	u8 role;
	u32 noa_duration[2];
	u32 noa_interval[2];
	u32 noa_start_time[2];
	u8 noa_count[2];
};

struct host_hal_data {
	u16 p2p_ps_offload;
};

struct host_dvobj {
	struct host_hal_data hal;
};

struct host_adapter {
	struct host_wdinfo wdinfo;
	struct host_mlme_ext_priv mlmeextpriv;
	struct host_sta_priv stapriv;
	struct host_dvobj dvobj;
};

u16 host_p2p_ps_offload_stored(void);
void host_p2p_ps_seed_offload(u16 v);
struct host_hal_data *host_p2p_ps_get_hal(struct _adapter *a);
u8 host_p2p_ps_wd_ctwindow(void *wd);
u8 host_p2p_ps_wd_opp_ps(void *wd);
u8 host_p2p_ps_wd_noa_num(void *wd);
u8 host_p2p_ps_wd_role(void *wd);
u32 host_p2p_ps_wd_noa_duration(void *wd, u8 i);
u32 host_p2p_ps_wd_noa_interval(void *wd, u8 i);
u32 host_p2p_ps_wd_noa_start(void *wd, u8 i);
u8 host_p2p_ps_wd_noa_count(void *wd, u8 i);
u8 host_p2p_ps_sta_macid(void *psta);
struct host_wdinfo *host_p2p_ps_get_wd(struct _adapter *a);
struct host_sta_priv *host_p2p_ps_get_stapriv(struct _adapter *a);
u8 *host_p2p_ps_network_mac(struct _adapter *a);
struct host_sta_info *rtw_get_stainfo(struct host_sta_priv *sp, u8 *mac);
u8 rtw_hal_get_port(struct _adapter *a);
struct host_dvobj *adapter_to_dvobj(struct _adapter *a);
int rtw_halmac_p2pps(struct host_dvobj *d, PHAL_P2P_PS_PARA p);
int rtw_mi_buddy_check_fwstate(struct _adapter *a, int s);
void _rtw_memset(void *p, int v, unsigned n);
void _rtw_memcpy(void *d, const void *s, unsigned n);

#endif /* HOST_HAL_COM_P2P_PS_TYPES_H */

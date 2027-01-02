// SPDX-License-Identifier: GPL-2.0
/* Host shims for W4-147 P2P PS offload L2 harness. */

#include <string.h>
#include "host_hal_com_p2p_ps_types.h"

static struct host_adapter g_adapter;
static struct host_sta_info g_sta;
static unsigned g_halmac_calls, g_halmac_last_count;
static HAL_P2P_PS_PARA g_halmac_last[4];
static u8 g_hw_port = 3;
static u32 g_buddy_fwstate;

void host_p2p_ps_reset(void)
{
	memset(&g_adapter, 0, sizeof(g_adapter));
	g_halmac_calls = g_halmac_last_count = 0;
	g_hw_port = 3;
	g_buddy_fwstate = 0;
}

struct _adapter *host_p2p_ps_adapter(void) { return (struct _adapter *)&g_adapter; }
void host_p2p_ps_set_hw_port(u8 p) { g_hw_port = p; }
void host_p2p_ps_set_buddy_asoc(u8 v)
{
	if (v)
		g_buddy_fwstate |= WIFI_ASOC_STATE;
	else
		g_buddy_fwstate &= ~WIFI_ASOC_STATE;
}

u16 host_p2p_ps_offload_stored(void)
{
	return g_adapter.dvobj.hal.p2p_ps_offload;
}

void host_p2p_ps_seed_offload(u16 v)
{
	g_adapter.dvobj.hal.p2p_ps_offload = v;
}

void host_p2p_ps_set_sta(u8 has_sta, u8 mac_id)
{
	g_adapter.stapriv.has_sta = has_sta;
	g_sta.cmn.mac_id = mac_id;
	g_adapter.stapriv.psta = has_sta ? &g_sta : NULL;
}

void host_p2p_ps_set_wdinfo(u8 ct, u8 opp, u8 noa_n, u8 role,
			    const u32 *dur, const u32 *ivl, const u32 *st, const u8 *cnt)
{
	struct host_wdinfo *w = &g_adapter.wdinfo;
	unsigned i;

	w->ctwindow = ct;
	w->opp_ps = opp;
	w->noa_num = noa_n;
	w->role = role;
	for (i = 0; i < 2; i++) {
		w->noa_duration[i] = dur ? dur[i] : 0;
		w->noa_interval[i] = ivl ? ivl[i] : 0;
		w->noa_start_time[i] = st ? st[i] : 0;
		w->noa_count[i] = cnt ? cnt[i] : 0;
	}
}

unsigned host_p2p_ps_halmac_call_count(void) { return g_halmac_calls; }
unsigned host_p2p_ps_halmac_capture_count(void) { return g_halmac_last_count; }

const HAL_P2P_PS_PARA *host_p2p_ps_halmac_capture(unsigned idx)
{
	return idx < g_halmac_last_count ? &g_halmac_last[idx] : NULL;
}

struct host_hal_data *host_p2p_ps_get_hal(struct _adapter *a)
{
	return a ? &((struct host_adapter *)a)->dvobj.hal : NULL;
}

u8 host_p2p_ps_wd_ctwindow(void *wd)
{
	return wd ? ((struct host_wdinfo *)wd)->ctwindow : 0;
}

u8 host_p2p_ps_wd_opp_ps(void *wd)
{
	return wd ? ((struct host_wdinfo *)wd)->opp_ps : 0;
}

u8 host_p2p_ps_wd_noa_num(void *wd)
{
	return wd ? ((struct host_wdinfo *)wd)->noa_num : 0;
}

u8 host_p2p_ps_wd_role(void *wd)
{
	return wd ? ((struct host_wdinfo *)wd)->role : 0;
}

u32 host_p2p_ps_wd_noa_duration(void *wd, u8 i)
{
	return wd && i < 2 ? ((struct host_wdinfo *)wd)->noa_duration[i] : 0;
}

u32 host_p2p_ps_wd_noa_interval(void *wd, u8 i)
{
	return wd && i < 2 ? ((struct host_wdinfo *)wd)->noa_interval[i] : 0;
}

u32 host_p2p_ps_wd_noa_start(void *wd, u8 i)
{
	return wd && i < 2 ? ((struct host_wdinfo *)wd)->noa_start_time[i] : 0;
}

u8 host_p2p_ps_wd_noa_count(void *wd, u8 i)
{
	return wd && i < 2 ? ((struct host_wdinfo *)wd)->noa_count[i] : 0;
}

u8 host_p2p_ps_sta_macid(void *psta)
{
	return psta ? ((struct host_sta_info *)psta)->cmn.mac_id : 0;
}

u8 *rtw_rust_hal_com_p2p_ps_hal_byte(struct _adapter *a)
{
	struct host_hal_data *hal = host_p2p_ps_get_hal(a);

	return hal ? (u8 *)&hal->p2p_ps_offload : NULL;
}

void *rtw_rust_hal_com_p2p_ps_wd(struct _adapter *a)
{
	return host_p2p_ps_get_wd(a);
}

void *rtw_rust_hal_com_p2p_ps_stapriv(struct _adapter *a)
{
	return host_p2p_ps_get_stapriv(a);
}

u8 *rtw_rust_hal_com_p2p_ps_network_mac(struct _adapter *a)
{
	return host_p2p_ps_network_mac(a);
}

u8 rtw_rust_hal_com_p2p_ps_wd_ctwindow(void *wd) { return host_p2p_ps_wd_ctwindow(wd); }
u8 rtw_rust_hal_com_p2p_ps_wd_opp_ps(void *wd) { return host_p2p_ps_wd_opp_ps(wd); }
u8 rtw_rust_hal_com_p2p_ps_wd_noa_num(void *wd) { return host_p2p_ps_wd_noa_num(wd); }
u8 rtw_rust_hal_com_p2p_ps_wd_role(void *wd) { return host_p2p_ps_wd_role(wd); }
u32 rtw_rust_hal_com_p2p_ps_wd_noa_duration(void *wd, u8 i)
{
	return host_p2p_ps_wd_noa_duration(wd, i);
}
u32 rtw_rust_hal_com_p2p_ps_wd_noa_interval(void *wd, u8 i)
{
	return host_p2p_ps_wd_noa_interval(wd, i);
}
u32 rtw_rust_hal_com_p2p_ps_wd_noa_start(void *wd, u8 i)
{
	return host_p2p_ps_wd_noa_start(wd, i);
}
u8 rtw_rust_hal_com_p2p_ps_wd_noa_count(void *wd, u8 i)
{
	return host_p2p_ps_wd_noa_count(wd, i);
}
u8 rtw_rust_hal_com_p2p_ps_sta_macid(void *psta)
{
	return host_p2p_ps_sta_macid(psta);
}

void *rtw_rust_hal_com_p2p_ps_lookup_sta(struct _adapter *a)
{
	u8 *mac = host_p2p_ps_network_mac(a);
	return rtw_get_stainfo(host_p2p_ps_get_stapriv(a), mac);
}

struct host_dvobj *rtw_rust_hal_com_adapter_to_dvobj(struct _adapter *a)
{
	return adapter_to_dvobj(a);
}

struct host_wdinfo *host_p2p_ps_get_wd(struct _adapter *a)
{
	return a ? &((struct host_adapter *)a)->wdinfo : NULL;
}

struct host_sta_priv *host_p2p_ps_get_stapriv(struct _adapter *a)
{
	return a ? &((struct host_adapter *)a)->stapriv : NULL;
}

u8 *host_p2p_ps_network_mac(struct _adapter *a)
{
	return a ? ((struct host_adapter *)a)->mlmeextpriv.mlmext_info.network.MacAddress : NULL;
}

u8 rtw_hal_get_port(struct _adapter *a) { (void)a; return g_hw_port; }

struct host_dvobj *adapter_to_dvobj(struct _adapter *a)
{
	return a ? &((struct host_adapter *)a)->dvobj : NULL;
}

struct host_sta_info *rtw_get_stainfo(struct host_sta_priv *sp, u8 *mac)
{
	(void)mac;
	return sp && sp->has_sta ? sp->psta : NULL;
}

int rtw_halmac_p2pps(struct host_dvobj *d, PHAL_P2P_PS_PARA p)
{
	(void)d;
	g_halmac_calls++;
	if (g_halmac_last_count < 4)
		memcpy(&g_halmac_last[g_halmac_last_count++], p, sizeof(*p));
	return 0;
}

int rtw_mi_buddy_check_fwstate(struct _adapter *a, int s)
{
	(void)a;
	return (g_buddy_fwstate & (u32)s) ? 1 : 0;
}

void _rtw_memset(void *p, int v, unsigned n) { memset(p, v, n); }
void _rtw_memcpy(void *d, const void *s, unsigned n) { memcpy(d, s, n); }

ccflags-y += $(USER_EXTRA_CFLAGS)
ccflags-y += -O2
#ccflags-y += -O3
#ccflags-y += -Wall
#ccflags-y += -Wextra
#ccflags-y += -Werror
#ccflags-y += -pedantic
#ccflags-y += -Wshadow -Wpointer-arith -Wcast-qual -Wstrict-prototypes -Wmissing-prototypes
#ccflags-y += -Wimplicit-fallthrough=1

ccflags-y += -Wno-unused-variable
#ccflags-y += -Wno-unused-value
#ccflags-y += -Wno-unused-label
#ccflags-y += -Wno-unused-parameter
#ccflags-y += -Wno-unused-function
#ccflags-y += -Wno-unused
#ccflags-y += -Wno-uninitialized

# Clang (LLVM=1 / RfL out-of-tree) turns several noisy diagnostics into errors.
# Keep these gated so default GCC / distro-header builds stay unchanged.
ifeq ($(LLVM),1)
ccflags-y += -Wno-missing-prototypes
ccflags-y += -Wno-missing-declarations
ccflags-y += -Wno-implicit-fallthrough
ccflags-y += -Wno-unused-function
ccflags-y += -Wno-unused-label
ccflags-y += -Wno-unused-parameter
ccflags-y += -Wno-uninitialized
ccflags-y += -Wno-address-of-packed-member
ccflags-y += -Wno-format
ccflags-y += -Wno-frame-larger-than=
ccflags-y += -Wno-vla
# Drop platform soft/hard-float flags under Clang; they fight kernel code model.
ccflags-remove-y += -mhard-float
ccflags-remove-y += -mfloat-abi=hard
endif

GCC_VER_49 := $(shell echo `$(CC) -dumpversion | cut -f1-2 -d.` \>= 4.9 | bc )
ifeq ($(GCC_VER_49),1)
ccflags-y += -Wno-date-time	# Fix compile error && warning on gcc 4.9 and later
endif

ccflags-y += -I$(src)/include

ldflags-y += --strip-debug

CONFIG_AUTOCFG_CP = n

########################## WIFI IC ############################
CONFIG_MULTIDRV = n
CONFIG_RTL8188E = n
CONFIG_RTL8812A = n
CONFIG_RTL8821A = n
CONFIG_RTL8192E = n
CONFIG_RTL8723B = n
CONFIG_RTL8814A = n
CONFIG_RTL8723C = n
CONFIG_RTL8188F = n
CONFIG_RTL8188GTV = n
CONFIG_RTL8822B = y
CONFIG_RTL8723D = n
CONFIG_RTL8821C = n
CONFIG_RTL8710B = n
CONFIG_RTL8192F = n
CONFIG_RTL8822C = n
CONFIG_RTL8814B = n
CONFIG_RTL8723F = n
######################### Interface ###########################
CONFIG_USB_HCI = y
CONFIG_PCI_HCI = n
CONFIG_SDIO_HCI = n
CONFIG_GSPI_HCI = n
########################## Features ###########################
CONFIG_AP_MODE = y
CONFIG_P2P = y
CONFIG_MP_INCLUDED = y
CONFIG_POWER_SAVING = y
CONFIG_IPS_MODE = default
CONFIG_LPS_MODE = default
CONFIG_USB_AUTOSUSPEND = n
CONFIG_HW_PWRP_DETECTION = n
CONFIG_BT_COEXIST = y
CONFIG_WAPI_SUPPORT = n
CONFIG_EFUSE_CONFIG_FILE = y
CONFIG_EXT_CLK = n
CONFIG_TRAFFIC_PROTECT = n
CONFIG_LOAD_PHY_PARA_FROM_FILE = y
CONFIG_TXPWR_BY_RATE = y
CONFIG_TXPWR_BY_RATE_EN = y
CONFIG_TXPWR_LIMIT = y
CONFIG_TXPWR_LIMIT_EN = n
CONFIG_RTW_CHPLAN = 0xFF
CONFIG_RTW_ADAPTIVITY_EN = disable
CONFIG_RTW_ADAPTIVITY_MODE = normal
CONFIG_SIGNAL_SCALE_MAPPING = n
CONFIG_80211W = y
CONFIG_REDUCE_TX_CPU_LOADING = n
CONFIG_BR_EXT = y
CONFIG_TDLS = n
CONFIG_WIFI_MONITOR = y
CONFIG_MCC_MODE = n
CONFIG_APPEND_VENDOR_IE_ENABLE = n
CONFIG_RTW_NAPI = y
CONFIG_RTW_GRO = y
CONFIG_RTW_NETIF_SG = y
CONFIG_RTW_IPCAM_APPLICATION = n
CONFIG_RTW_REPEATER_SON = n
CONFIG_ICMP_VOQ = n
CONFIG_IP_R_MONITOR = n #arp VOQ and high rate
# user priority mapping rule : tos, dscp
CONFIG_RTW_UP_MAPPING_RULE = tos
CONFIG_RTW_MBO = n
CONFIG_RTW_80211K = n
CONFIG_RTW_IOCTL_SET_COUNTRY = y
########################## Android ###########################
# CONFIG_RTW_ANDROID - 0: no Android, 4/5/6/7/8/9/10/11 : Android version
CONFIG_RTW_ANDROID = 0

ifeq ($(shell test $(CONFIG_RTW_ANDROID) -gt 0; echo $$?), 0)
ccflags-y += -DCONFIG_RTW_ANDROID=$(CONFIG_RTW_ANDROID)
endif

########################## Debug ###########################
CONFIG_RTW_DEBUG = y
# default log level is _DRV_INFO_ = 4,
# please refer to "How_to_set_driver_debug_log_level.doc" to set the available level.
CONFIG_RTW_LOG_LEVEL = 3

# enable /proc/net/rtlxxxx/ debug interfaces
CONFIG_PROC_DEBUG = y

######################## Wake On Lan ##########################
CONFIG_WOWLAN = n
CONFIG_FWLPS_IN_IPS = n
#bit3: ARP enable, bit2: deauth, bit1: unicast, bit0: magic pkt.
CONFIG_WAKEUP_TYPE = 0xf
CONFIG_WOW_LPS_MODE = default
#bit0: disBBRF off, #bit1: Wireless remote controller (WRC)
CONFIG_SUSPEND_TYPE = 0
CONFIG_WOW_STA_MIX = n
CONFIG_GPIO_WAKEUP = n
CONFIG_TSF_RESET_OFFLOAD = n
CONFIG_GPIO_API = n
# Please contact with RTK support team first. After getting the agreement from RTK support team, 
# you are just able to modify the CONFIG_WAKEUP_GPIO_IDX with customized requirement.
CONFIG_WAKEUP_GPIO_IDX = default
CONFIG_HIGH_ACTIVE_DEV2HST = n
######### only for USB #########
CONFIG_ONE_PIN_GPIO = n
CONFIG_HIGH_ACTIVE_HST2DEV = n
CONFIG_PNO_SUPPORT = n
CONFIG_PNO_SET_DEBUG = n
CONFIG_AP_WOWLAN = n
CONFIG_P2P_WOWLAN = n
# Part of WoWLAN. Off unless the build asks for them. Do not force these from
# the Rust block: CONFIG_WOWLAN changes struct _ADAPTER layout.
CONFIG_WAR_OFFLOAD = n
CONFIG_OFFLOAD_MDNS_V4 = n
CONFIG_OFFLOAD_MDNS_V6 = n
######### Notify SDIO Host Keep Power During Syspend ##########
CONFIG_RTW_SDIO_PM_KEEP_POWER = y
###################### MP HW TX MODE FOR VHT #######################
CONFIG_MP_VHT_HW_TX_MODE = n
###################### ROAMING #####################################
CONFIG_LAYER2_ROAMING = y
#bit0: ROAM_ON_EXPIRED, #bit1: ROAM_ON_RESUME, #bit2: ROAM_ACTIVE
CONFIG_ROAMING_FLAG = 0x3
###################### Platform Related #######################
CONFIG_PLATFORM_I386_PC = y
CONFIG_PLATFORM_ANDROID_X86 = n
CONFIG_PLATFORM_ANDROID_INTEL_X86 = n
CONFIG_PLATFORM_JB_X86 = n
CONFIG_PLATFORM_ARM_S3C2K4 = n
CONFIG_PLATFORM_ARM_PXA2XX = n
CONFIG_PLATFORM_ARM_S3C6K4 = n
CONFIG_PLATFORM_MIPS_RMI = n
CONFIG_PLATFORM_RTD2880B = n
CONFIG_PLATFORM_MIPS_AR9132 = n
CONFIG_PLATFORM_RTK_DMP = n
CONFIG_PLATFORM_MIPS_PLM = n
CONFIG_PLATFORM_MSTAR389 = n
CONFIG_PLATFORM_MT53XX = n
CONFIG_PLATFORM_ARM_MX51_241H = n
CONFIG_PLATFORM_FS_MX61 = n
CONFIG_PLATFORM_ACTIONS_ATJ227X = n
CONFIG_PLATFORM_TEGRA3_CARDHU = n
CONFIG_PLATFORM_TEGRA4_DALMORE = n
CONFIG_PLATFORM_ARM_TCC8900 = n
CONFIG_PLATFORM_ARM_TCC8920 = n
CONFIG_PLATFORM_ARM_TCC8920_JB42 = n
CONFIG_PLATFORM_ARM_TCC8930_JB42 = n
CONFIG_PLATFORM_ARM_RK2818 = n
CONFIG_PLATFORM_ARM_RK3066 = n
CONFIG_PLATFORM_ARM_RK3188 = n
CONFIG_PLATFORM_ARM_URBETTER = n
CONFIG_PLATFORM_ARM_TI_PANDA = n
CONFIG_PLATFORM_MIPS_JZ4760 = n
CONFIG_PLATFORM_DMP_PHILIPS = n
CONFIG_PLATFORM_MSTAR_TITANIA12 = n
CONFIG_PLATFORM_MSTAR = n
CONFIG_PLATFORM_SZEBOOK = n
CONFIG_PLATFORM_ARM_SUNxI = n
CONFIG_PLATFORM_ARM_SUN6I = n
CONFIG_PLATFORM_ARM_SUN7I = n
CONFIG_PLATFORM_ARM_SUN8I_W3P1 = n
CONFIG_PLATFORM_ARM_SUN8I_W5P1 = n
CONFIG_PLATFORM_ACTIONS_ATM702X = n
CONFIG_PLATFORM_ACTIONS_ATV5201 = n
CONFIG_PLATFORM_ACTIONS_ATM705X = n
CONFIG_PLATFORM_ARM_SUN50IW1P1 = n
CONFIG_PLATFORM_ARM_RTD299X = n
CONFIG_PLATFORM_ARM_LGE = n
CONFIG_PLATFORM_ARM_SPREADTRUM_6820 = n
CONFIG_PLATFORM_ARM_SPREADTRUM_8810 = n
CONFIG_PLATFORM_ARM_WMT = n
CONFIG_PLATFORM_TI_DM365 = n
CONFIG_PLATFORM_MOZART = n
CONFIG_PLATFORM_RTK119X = n
CONFIG_PLATFORM_RTK119X_AM = n
CONFIG_PLATFORM_RTK129X = n
CONFIG_PLATFORM_RTK1319 = n
CONFIG_PLATFORM_RTK390X = n
CONFIG_PLATFORM_NOVATEK_NT72668 = n
CONFIG_PLATFORM_HISILICON = n
CONFIG_PLATFORM_HISILICON_HI3798 = n
CONFIG_PLATFORM_NV_TK1 = n
CONFIG_PLATFORM_NV_TK1_UBUNTU = n
CONFIG_PLATFORM_RTL8197D = n
CONFIG_PLATFORM_AML_S905 = n
CONFIG_PLATFORM_ZTE_ZX296716 = n
CONFIG_PLATFORM_RISCV_LIPI4A = n
########### CUSTOMER ################################
CONFIG_CUSTOMER_HUAWEI_GENERAL = n

CONFIG_DRVEXT_MODULE = n

export TopDIR ?= $(shell pwd)

########### COMMON  #################################
ifeq ($(CONFIG_GSPI_HCI), y)
HCI_NAME = gspi
endif

ifeq ($(CONFIG_SDIO_HCI), y)
HCI_NAME = sdio
endif

ifeq ($(CONFIG_USB_HCI), y)
HCI_NAME = usb
endif

ifeq ($(CONFIG_PCI_HCI), y)
HCI_NAME = pci
endif


_OS_INTFS_FILES :=	os_dep/osdep_service.o \
			os_dep/linux/os_intfs.o \
			os_dep/linux/$(HCI_NAME)_intf.o \
			os_dep/linux/$(HCI_NAME)_ops_linux.o \
			os_dep/linux/ioctl_linux.o \
			os_dep/linux/xmit_linux.o \
			os_dep/linux/mlme_linux.o \
			os_dep/linux/recv_linux.o \
			os_dep/linux/ioctl_cfg80211.o \
			os_dep/linux/rtw_cfgvendor.o \
			os_dep/linux/wifi_regd.o \
			os_dep/linux/rtw_android.o \
			os_dep/linux/rtw_proc.o \
			os_dep/linux/nlrtw.o \
			os_dep/linux/rtw_rhashtable.o

ifeq ($(CONFIG_MP_INCLUDED), y)
_OS_INTFS_FILES += os_dep/linux/ioctl_mp.o
endif

ifeq ($(CONFIG_SDIO_HCI), y)
_OS_INTFS_FILES += os_dep/linux/custom_gpio_linux.o
_OS_INTFS_FILES += os_dep/linux/$(HCI_NAME)_ops_linux.o
endif

ifeq ($(CONFIG_GSPI_HCI), y)
_OS_INTFS_FILES += os_dep/linux/custom_gpio_linux.o
_OS_INTFS_FILES += os_dep/linux/$(HCI_NAME)_ops_linux.o
endif


ifeq ($(CONFIG_RUST),)
_HAL_INTF_OBJ := hal/hal_intf.o
else
_HAL_INTF_OBJ := hal/hal_intf_rest.o
endif

ifeq ($(CONFIG_RUST),)
_HAL_PHY_OBJ := hal/hal_phy.o
else
_HAL_PHY_OBJ := hal/hal_phy_rest.o
endif

ifeq ($(CONFIG_RUST),)
_HAL_DM_OBJ := hal/hal_dm.o
else
_HAL_DM_OBJ := hal/hal_dm_rest.o
endif

ifeq ($(CONFIG_USB_HCI), y)
ifeq ($(CONFIG_RUST),)
_HAL_HCI_OBJ := hal/hal_hci/hal_usb.o
else
_HAL_HCI_OBJ := hal/hal_hci/hal_usb_rest.o
endif
else
_HAL_HCI_OBJ := hal/hal_hci/hal_$(HCI_NAME).o
endif

_HAL_INTFS_FILES :=	$(_HAL_INTF_OBJ) \
			hal/hal_com_phycfg.o \
			$(_HAL_PHY_OBJ) \
			$(_HAL_DM_OBJ) \
			hal/hal_dm_acs.o \
			hal/hal_btcoex_wifionly.o \
			hal/hal_btcoex.o \
			hal/hal_mp.o \
			hal/hal_mcc.o \
			$(_HAL_HCI_OBJ) \
			hal/led/hal_led.o \
			hal/led/hal_$(HCI_NAME)_led.o

ifeq ($(CONFIG_RUST),)
_HAL_INTFS_FILES += hal/hal_com.o
else
_HAL_INTFS_FILES += hal/hal_com_rest.o
endif

ccflags-y += -I$(src)/platform
_PLATFORM_FILES := platform/platform_ops.o

ccflags-y += -I$(src)/hal/btc

########### HAL_RTL8188E #################################
ifeq ($(CONFIG_RTL8188E), y)

RTL871X = rtl8188e
ifeq ($(CONFIG_SDIO_HCI), y)
MODULE_NAME = 8189es
endif

ifeq ($(CONFIG_GSPI_HCI), y)
MODULE_NAME = 8189es
endif

ifeq ($(CONFIG_USB_HCI), y)
MODULE_NAME = 8188eu
endif

ifeq ($(CONFIG_PCI_HCI), y)
MODULE_NAME = 8188ee
endif
ccflags-y += -DCONFIG_RTL8188E

_HAL_INTFS_FILES +=	hal/HalPwrSeqCmd.o \
					hal/$(RTL871X)/Hal8188EPwrSeq.o\
					hal/$(RTL871X)/$(RTL871X)_xmit.o\
					hal/$(RTL871X)/$(RTL871X)_sreset.o

_HAL_INTFS_FILES +=	hal/$(RTL871X)/$(RTL871X)_hal_init.o \
			hal/$(RTL871X)/$(RTL871X)_phycfg.o \
			hal/$(RTL871X)/$(RTL871X)_rf6052.o \
			hal/$(RTL871X)/$(RTL871X)_dm.o \
			hal/$(RTL871X)/$(RTL871X)_rxdesc.o \
			hal/$(RTL871X)/$(RTL871X)_cmd.o \
			hal/$(RTL871X)/hal8188e_s_fw.o \
			hal/$(RTL871X)/hal8188e_t_fw.o \
			hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_halinit.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_NAME)_led.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_NAME)_xmit.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_NAME)_recv.o

ifeq ($(CONFIG_SDIO_HCI), y)
_HAL_INTFS_FILES += hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_ops.o
else
ifeq ($(CONFIG_GSPI_HCI), y)
_HAL_INTFS_FILES += hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_ops.o
else
_HAL_INTFS_FILES += hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_ops_linux.o
endif
endif

ifeq ($(CONFIG_USB_HCI), y)
_HAL_INTFS_FILES +=hal/efuse/$(RTL871X)/HalEfuseMask8188E_USB.o
endif
ifeq ($(CONFIG_PCI_HCI), y)
_HAL_INTFS_FILES +=hal/efuse/$(RTL871X)/HalEfuseMask8188E_PCIE.o
endif
ifeq ($(CONFIG_SDIO_HCI), y)
_HAL_INTFS_FILES +=hal/efuse/$(RTL871X)/HalEfuseMask8188E_SDIO.o
endif

endif

########### HAL_RTL8192E #################################
ifeq ($(CONFIG_RTL8192E), y)

RTL871X = rtl8192e
ifeq ($(CONFIG_SDIO_HCI), y)
MODULE_NAME = 8192es
endif

ifeq ($(CONFIG_USB_HCI), y)
MODULE_NAME = 8192eu
endif

ifeq ($(CONFIG_PCI_HCI), y)
MODULE_NAME = 8192ee
endif
ccflags-y += -DCONFIG_RTL8192E
_HAL_INTFS_FILES += hal/HalPwrSeqCmd.o \
					hal/$(RTL871X)/Hal8192EPwrSeq.o\
					hal/$(RTL871X)/$(RTL871X)_xmit.o\
					hal/$(RTL871X)/$(RTL871X)_sreset.o

_HAL_INTFS_FILES +=	hal/$(RTL871X)/$(RTL871X)_hal_init.o \
			hal/$(RTL871X)/$(RTL871X)_phycfg.o \
			hal/$(RTL871X)/$(RTL871X)_rf6052.o \
			hal/$(RTL871X)/$(RTL871X)_dm.o \
			hal/$(RTL871X)/$(RTL871X)_rxdesc.o \
			hal/$(RTL871X)/$(RTL871X)_cmd.o \
			hal/$(RTL871X)/hal8192e_fw.o \
			hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_halinit.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_NAME)_led.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_NAME)_xmit.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_NAME)_recv.o

ifeq ($(CONFIG_SDIO_HCI), y)
_HAL_INTFS_FILES += hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_ops.o
else
ifeq ($(CONFIG_GSPI_HCI), y)
_HAL_INTFS_FILES += hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_ops.o
else
_HAL_INTFS_FILES += hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_ops_linux.o
endif
endif

ifeq ($(CONFIG_USB_HCI), y)
_HAL_INTFS_FILES +=hal/efuse/$(RTL871X)/HalEfuseMask8192E_USB.o
endif
ifeq ($(CONFIG_PCI_HCI), y)
_HAL_INTFS_FILES +=hal/efuse/$(RTL871X)/HalEfuseMask8192E_PCIE.o
endif
ifeq ($(CONFIG_SDIO_HCI), y)
_HAL_INTFS_FILES +=hal/efuse/$(RTL871X)/HalEfuseMask8192E_SDIO.o
endif

ifeq ($(CONFIG_BT_COEXIST), y)
_BTC_FILES += hal/btc/halbtc8192e1ant.o \
				hal/btc/halbtc8192e2ant.o
endif

endif

########### HAL_RTL8812A_RTL8821A #################################

ifneq ($(CONFIG_RTL8812A)_$(CONFIG_RTL8821A), n_n)

RTL871X = rtl8812a
ifeq ($(CONFIG_USB_HCI), y)
MODULE_NAME = 8812au
endif
ifeq ($(CONFIG_PCI_HCI), y)
MODULE_NAME = 8812ae
endif
ifeq ($(CONFIG_SDIO_HCI), y)
MODULE_NAME = 8812as
endif

_HAL_INTFS_FILES +=  hal/HalPwrSeqCmd.o \
					hal/$(RTL871X)/Hal8812PwrSeq.o \
					hal/$(RTL871X)/Hal8821APwrSeq.o\
					hal/$(RTL871X)/$(RTL871X)_xmit.o\
					hal/$(RTL871X)/$(RTL871X)_sreset.o

_HAL_INTFS_FILES +=	hal/$(RTL871X)/$(RTL871X)_hal_init.o \
			hal/$(RTL871X)/$(RTL871X)_phycfg.o \
			hal/$(RTL871X)/$(RTL871X)_rf6052.o \
			hal/$(RTL871X)/$(RTL871X)_dm.o \
			hal/$(RTL871X)/$(RTL871X)_rxdesc.o \
			hal/$(RTL871X)/$(RTL871X)_cmd.o \
			hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_halinit.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_NAME)_led.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_NAME)_xmit.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_NAME)_recv.o

ifeq ($(CONFIG_SDIO_HCI), y)
_HAL_INTFS_FILES += hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_ops.o
else
ifeq ($(CONFIG_GSPI_HCI), y)
_HAL_INTFS_FILES += hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_ops.o
else
_HAL_INTFS_FILES += hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_ops_linux.o
endif
endif

ifeq ($(CONFIG_RTL8812A), y)
ifeq ($(CONFIG_USB_HCI), y)
_HAL_INTFS_FILES +=hal/efuse/$(RTL871X)/HalEfuseMask8812A_USB.o
endif
ifeq ($(CONFIG_PCI_HCI), y)
_HAL_INTFS_FILES +=hal/efuse/$(RTL871X)/HalEfuseMask8812A_PCIE.o
endif
endif
ifeq ($(CONFIG_RTL8821A), y)
ifeq ($(CONFIG_USB_HCI), y)
_HAL_INTFS_FILES +=hal/efuse/$(RTL871X)/HalEfuseMask8821A_USB.o
endif
ifeq ($(CONFIG_PCI_HCI), y)
_HAL_INTFS_FILES +=hal/efuse/$(RTL871X)/HalEfuseMask8821A_PCIE.o
endif
ifeq ($(CONFIG_SDIO_HCI), y)
_HAL_INTFS_FILES +=hal/efuse/$(RTL871X)/HalEfuseMask8821A_SDIO.o
endif
endif

ifeq ($(CONFIG_RTL8812A), y)
ccflags-y += -DCONFIG_RTL8812A
_HAL_INTFS_FILES +=	hal/rtl8812a/hal8812a_fw.o
endif

ifeq ($(CONFIG_RTL8821A), y)

ifeq ($(CONFIG_RTL8812A), n)

RTL871X = rtl8821a
ifeq ($(CONFIG_USB_HCI), y)
ifeq ($(CONFIG_BT_COEXIST), y)
MODULE_NAME := 8821au
else
MODULE_NAME := 8811au
endif
endif
ifeq ($(CONFIG_PCI_HCI), y)
MODULE_NAME := 8821ae
endif
ifeq ($(CONFIG_SDIO_HCI), y)
MODULE_NAME := 8821as
endif

endif

ccflags-y += -DCONFIG_RTL8821A

_HAL_INTFS_FILES +=	hal/rtl8812a/hal8821a_fw.o

endif

ifeq ($(CONFIG_BT_COEXIST), y)
ifeq ($(CONFIG_RTL8812A), y)
_BTC_FILES += hal/btc/halbtc8812a1ant.o \
				hal/btc/halbtc8812a2ant.o
endif
ifeq ($(CONFIG_RTL8821A), y)
_BTC_FILES += hal/btc/halbtc8821a1ant.o \
				hal/btc/halbtc8821a2ant.o
endif
endif

endif

########### HAL_RTL8723B #################################
ifeq ($(CONFIG_RTL8723B), y)

RTL871X = rtl8723b
ifeq ($(CONFIG_USB_HCI), y)
MODULE_NAME = 8723bu
endif
ifeq ($(CONFIG_PCI_HCI), y)
MODULE_NAME = 8723be
endif
ifeq ($(CONFIG_SDIO_HCI), y)
MODULE_NAME = 8723bs
endif

ccflags-y += -DCONFIG_RTL8723B

_HAL_INTFS_FILES += hal/HalPwrSeqCmd.o \
					hal/$(RTL871X)/Hal8723BPwrSeq.o\
					hal/$(RTL871X)/$(RTL871X)_sreset.o

_HAL_INTFS_FILES +=	hal/$(RTL871X)/$(RTL871X)_hal_init.o \
			hal/$(RTL871X)/$(RTL871X)_phycfg.o \
			hal/$(RTL871X)/$(RTL871X)_rf6052.o \
			hal/$(RTL871X)/$(RTL871X)_dm.o \
			hal/$(RTL871X)/$(RTL871X)_rxdesc.o \
			hal/$(RTL871X)/$(RTL871X)_cmd.o \
			hal/$(RTL871X)/hal8723b_fw.o

_HAL_INTFS_FILES +=	\
			hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_halinit.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_NAME)_led.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_NAME)_xmit.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_NAME)_recv.o

ifeq ($(CONFIG_PCI_HCI), y)
_HAL_INTFS_FILES += hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_ops_linux.o
else
_HAL_INTFS_FILES += hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_ops.o
endif

ifeq ($(CONFIG_USB_HCI), y)
_HAL_INTFS_FILES +=hal/efuse/$(RTL871X)/HalEfuseMask8723B_USB.o
endif
ifeq ($(CONFIG_PCI_HCI), y)
_HAL_INTFS_FILES +=hal/efuse/$(RTL871X)/HalEfuseMask8723B_PCIE.o
endif
ifeq ($(CONFIG_SDIO_HCI), y)
_HAL_INTFS_FILES +=hal/efuse/$(RTL871X)/HalEfuseMask8723B_SDIO.o
endif

_BTC_FILES += hal/btc/halbtc8723bwifionly.o
ifeq ($(CONFIG_BT_COEXIST), y)
_BTC_FILES += hal/btc/halbtc8723b1ant.o \
				hal/btc/halbtc8723b2ant.o
endif

endif

########### HAL_RTL8814A #################################
ifeq ($(CONFIG_RTL8814A), y)
## ADD NEW VHT MP HW TX MODE ##
#ccflags-y += -DCONFIG_MP_VHT_HW_TX_MODE
#CONFIG_MP_VHT_HW_TX_MODE = y
##########################################
RTL871X = rtl8814a
ifeq ($(CONFIG_USB_HCI), y)
MODULE_NAME = 8814au
endif
ifeq ($(CONFIG_PCI_HCI), y)
MODULE_NAME = 8814ae
endif
ifeq ($(CONFIG_SDIO_HCI), y)
MODULE_NAME = 8814as
endif

ccflags-y += -DCONFIG_RTL8814A

_HAL_INTFS_FILES +=  hal/HalPwrSeqCmd.o \
					hal/$(RTL871X)/Hal8814PwrSeq.o \
					hal/$(RTL871X)/$(RTL871X)_xmit.o\
					hal/$(RTL871X)/$(RTL871X)_sreset.o

_HAL_INTFS_FILES +=	hal/$(RTL871X)/$(RTL871X)_hal_init.o \
			hal/$(RTL871X)/$(RTL871X)_phycfg.o \
			hal/$(RTL871X)/$(RTL871X)_rf6052.o \
			hal/$(RTL871X)/$(RTL871X)_dm.o \
			hal/$(RTL871X)/$(RTL871X)_rxdesc.o \
			hal/$(RTL871X)/$(RTL871X)_cmd.o \
			hal/$(RTL871X)/hal8814a_fw.o


_HAL_INTFS_FILES +=	\
			hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_halinit.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_NAME)_led.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_NAME)_xmit.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_NAME)_recv.o

ifeq ($(CONFIG_SDIO_HCI), y)
_HAL_INTFS_FILES += hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_ops.o
else
ifeq ($(CONFIG_GSPI_HCI), y)
_HAL_INTFS_FILES += hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_ops.o
else
_HAL_INTFS_FILES += hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_ops_linux.o
endif
endif

ifeq ($(CONFIG_USB_HCI), y)
_HAL_INTFS_FILES +=hal/efuse/$(RTL871X)/HalEfuseMask8814A_USB.o
endif
ifeq ($(CONFIG_PCI_HCI), y)
_HAL_INTFS_FILES +=hal/efuse/$(RTL871X)/HalEfuseMask8814A_PCIE.o
endif

ifeq ($(CONFIG_BT_COEXIST), y)
_BTC_FILES += hal/btc/halbtc8814a2ant.o
endif
endif

########### HAL_RTL8723C #################################
ifeq ($(CONFIG_RTL8723C), y)

RTL871X = rtl8703b
ifeq ($(CONFIG_USB_HCI), y)
MODULE_NAME = 8723cu
MODULE_SUB_NAME = 8703bu
endif
ifeq ($(CONFIG_PCI_HCI), y)
MODULE_NAME = 8723ce
MODULE_SUB_NAME = 8703be
endif
ifeq ($(CONFIG_SDIO_HCI), y)
MODULE_NAME = 8723cs
MODULE_SUB_NAME = 8703bs
endif

ccflags-y += -DCONFIG_RTL8703B

_HAL_INTFS_FILES += hal/HalPwrSeqCmd.o \
					hal/$(RTL871X)/Hal8703BPwrSeq.o\
					hal/$(RTL871X)/$(RTL871X)_sreset.o

_HAL_INTFS_FILES +=	hal/$(RTL871X)/$(RTL871X)_hal_init.o \
			hal/$(RTL871X)/$(RTL871X)_phycfg.o \
			hal/$(RTL871X)/$(RTL871X)_rf6052.o \
			hal/$(RTL871X)/$(RTL871X)_dm.o \
			hal/$(RTL871X)/$(RTL871X)_rxdesc.o \
			hal/$(RTL871X)/$(RTL871X)_cmd.o \
			hal/$(RTL871X)/hal8703b_fw.o

_HAL_INTFS_FILES +=	\
			hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_halinit.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_SUB_NAME)_led.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_SUB_NAME)_xmit.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_SUB_NAME)_recv.o

ifeq ($(CONFIG_PCI_HCI), y)
_HAL_INTFS_FILES += hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_ops_linux.o
else
_HAL_INTFS_FILES += hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_ops.o
endif

ifeq ($(CONFIG_USB_HCI), y)
_HAL_INTFS_FILES +=hal/efuse/$(RTL871X)/HalEfuseMask8703B_USB.o
endif
ifeq ($(CONFIG_PCI_HCI), y)
_HAL_INTFS_FILES +=hal/efuse/$(RTL871X)/HalEfuseMask8703B_PCIE.o
endif

ifeq ($(CONFIG_BT_COEXIST), y)
_BTC_FILES += hal/btc/halbtc8703b1ant.o
endif

endif

########### HAL_RTL8723D #################################
ifeq ($(CONFIG_RTL8723D), y)

RTL871X = rtl8723d
ifeq ($(CONFIG_USB_HCI), y)
MODULE_NAME = 8723du
MODULE_SUB_NAME = 8723du
endif
ifeq ($(CONFIG_PCI_HCI), y)
MODULE_NAME = 8723de
MODULE_SUB_NAME = 8723de
endif
ifeq ($(CONFIG_SDIO_HCI), y)
MODULE_NAME = 8723ds
MODULE_SUB_NAME = 8723ds
endif

ccflags-y += -DCONFIG_RTL8723D

_HAL_INTFS_FILES += hal/HalPwrSeqCmd.o \
					hal/$(RTL871X)/Hal8723DPwrSeq.o\
					hal/$(RTL871X)/$(RTL871X)_sreset.o

_HAL_INTFS_FILES +=	hal/$(RTL871X)/$(RTL871X)_hal_init.o \
			hal/$(RTL871X)/$(RTL871X)_phycfg.o \
			hal/$(RTL871X)/$(RTL871X)_rf6052.o \
			hal/$(RTL871X)/$(RTL871X)_dm.o \
			hal/$(RTL871X)/$(RTL871X)_rxdesc.o \
			hal/$(RTL871X)/$(RTL871X)_cmd.o \
			hal/$(RTL871X)/hal8723d_fw.o \
			hal/$(RTL871X)/$(RTL871X)_lps_poff.o


_HAL_INTFS_FILES +=	\
			hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_halinit.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_SUB_NAME)_led.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_SUB_NAME)_xmit.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_SUB_NAME)_recv.o

ifeq ($(CONFIG_PCI_HCI), y)
_HAL_INTFS_FILES += hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_ops_linux.o
else
_HAL_INTFS_FILES += hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_ops.o
endif

ifeq ($(CONFIG_USB_HCI), y)
_HAL_INTFS_FILES +=hal/efuse/$(RTL871X)/HalEfuseMask8723D_USB.o
endif
ifeq ($(CONFIG_PCI_HCI), y)
_HAL_INTFS_FILES +=hal/efuse/$(RTL871X)/HalEfuseMask8723D_PCIE.o
endif

ifeq ($(CONFIG_BT_COEXIST), y)
_BTC_FILES += hal/btc/halbtc8723d1ant.o \
				hal/btc/halbtc8723d2ant.o
endif

endif

########### HAL_RTL8723F #################################
ifeq ($(CONFIG_RTL8723F), y)
RTL871X := rtl8723f
ifeq ($(CONFIG_USB_HCI), y)
MODULE_NAME = 8723fu
endif
ifeq ($(CONFIG_SDIO_HCI), y)
MODULE_NAME = 8723fs
endif

endif

########### HAL_RTL8188F #################################
ifeq ($(CONFIG_RTL8188F), y)

RTL871X = rtl8188f
ifeq ($(CONFIG_USB_HCI), y)
MODULE_NAME = 8188fu
endif
ifeq ($(CONFIG_PCI_HCI), y)
MODULE_NAME = 8188fe
endif
ifeq ($(CONFIG_SDIO_HCI), y)
MODULE_NAME = 8189fs
endif

ccflags-y += -DCONFIG_RTL8188F

_HAL_INTFS_FILES += hal/HalPwrSeqCmd.o \
					hal/$(RTL871X)/Hal8188FPwrSeq.o\
					hal/$(RTL871X)/$(RTL871X)_sreset.o

_HAL_INTFS_FILES +=	hal/$(RTL871X)/$(RTL871X)_hal_init.o \
			hal/$(RTL871X)/$(RTL871X)_phycfg.o \
			hal/$(RTL871X)/$(RTL871X)_rf6052.o \
			hal/$(RTL871X)/$(RTL871X)_dm.o \
			hal/$(RTL871X)/$(RTL871X)_rxdesc.o \
			hal/$(RTL871X)/$(RTL871X)_cmd.o \
			hal/$(RTL871X)/hal8188f_fw.o

_HAL_INTFS_FILES +=	\
			hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_halinit.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_NAME)_led.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_NAME)_xmit.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_NAME)_recv.o

ifeq ($(CONFIG_PCI_HCI), y)
_HAL_INTFS_FILES += hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_ops_linux.o
else
_HAL_INTFS_FILES += hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_ops.o
endif

ifeq ($(CONFIG_USB_HCI), y)
_HAL_INTFS_FILES +=hal/efuse/$(RTL871X)/HalEfuseMask8188F_USB.o
endif

ifeq ($(CONFIG_SDIO_HCI), y)
_HAL_INTFS_FILES +=hal/efuse/$(RTL871X)/HalEfuseMask8188F_SDIO.o
endif

endif

########### HAL_RTL8188GTV #################################
ifeq ($(CONFIG_RTL8188GTV), y)
rustflags-y += --cfg config_fw_offload_set_txpwr_idx

RTL871X = rtl8188gtv
ifeq ($(CONFIG_USB_HCI), y)
MODULE_NAME = 8188gtvu
endif
ifeq ($(CONFIG_SDIO_HCI), y)
MODULE_NAME = 8189gtvs
endif

ccflags-y += -DCONFIG_RTL8188GTV

_HAL_INTFS_FILES += hal/HalPwrSeqCmd.o \
					hal/$(RTL871X)/Hal8188GTVPwrSeq.o\
					hal/$(RTL871X)/$(RTL871X)_sreset.o

_HAL_INTFS_FILES +=	hal/$(RTL871X)/$(RTL871X)_hal_init.o \
			hal/$(RTL871X)/$(RTL871X)_phycfg.o \
			hal/$(RTL871X)/$(RTL871X)_rf6052.o \
			hal/$(RTL871X)/$(RTL871X)_dm.o \
			hal/$(RTL871X)/$(RTL871X)_rxdesc.o \
			hal/$(RTL871X)/$(RTL871X)_cmd.o \
			hal/$(RTL871X)/hal8188gtv_fw.o

_HAL_INTFS_FILES +=	\
			hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_halinit.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_NAME)_led.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_NAME)_xmit.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_NAME)_recv.o

ifeq ($(CONFIG_PCI_HCI), y)
_HAL_INTFS_FILES += hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_ops_linux.o
else
_HAL_INTFS_FILES += hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_ops.o
endif

ifeq ($(CONFIG_USB_HCI), y)
_HAL_INTFS_FILES +=hal/efuse/$(RTL871X)/HalEfuseMask8188GTV_USB.o
endif

ifeq ($(CONFIG_SDIO_HCI), y)
_HAL_INTFS_FILES +=hal/efuse/$(RTL871X)/HalEfuseMask8188GTV_SDIO.o
endif

endif

########### HAL_RTL8822B #################################
ifeq ($(CONFIG_RTL8822B), y)
RTL871X := rtl8822b
ifeq ($(CONFIG_USB_HCI), y)
ifeq ($(CONFIG_BT_COEXIST), n)
MODULE_NAME = 8812bu
else
MODULE_NAME = 88x2bu
endif
endif
ifeq ($(CONFIG_PCI_HCI), y)
MODULE_NAME = 88x2be
endif
ifeq ($(CONFIG_SDIO_HCI), y)
MODULE_NAME = 88x2bs
endif

endif
########### HAL_RTL8821C #################################
ifeq ($(CONFIG_RTL8821C), y)
RTL871X := rtl8821c
ifeq ($(CONFIG_USB_HCI), y)
MODULE_NAME = 8821cu
endif
ifeq ($(CONFIG_PCI_HCI), y)
MODULE_NAME = 8821ce
endif
ifeq ($(CONFIG_SDIO_HCI), y)
MODULE_NAME = 8821cs
endif

endif

########### HAL_RTL8710B #################################
ifeq ($(CONFIG_RTL8710B), y)

RTL871X = rtl8710b
ifeq ($(CONFIG_USB_HCI), y)
MODULE_NAME = 8710bu
MODULE_SUB_NAME = 8710bu
endif

ccflags-y += -DCONFIG_RTL8710B
rustflags-y += --cfg CONFIG_RTL8710B

_HAL_INTFS_FILES += hal/HalPwrSeqCmd.o \
					hal/$(RTL871X)/Hal8710BPwrSeq.o\
					hal/$(RTL871X)/$(RTL871X)_sreset.o

_HAL_INTFS_FILES +=	hal/$(RTL871X)/$(RTL871X)_hal_init.o \
			hal/$(RTL871X)/$(RTL871X)_phycfg.o \
			hal/$(RTL871X)/$(RTL871X)_rf6052.o \
			hal/$(RTL871X)/$(RTL871X)_dm.o \
			hal/$(RTL871X)/$(RTL871X)_rxdesc.o \
			hal/$(RTL871X)/$(RTL871X)_cmd.o \
			hal/$(RTL871X)/hal8710b_fw.o \
			hal/$(RTL871X)/$(RTL871X)_lps_poff.o


_HAL_INTFS_FILES +=	\
			hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_halinit.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_SUB_NAME)_led.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_SUB_NAME)_xmit.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_SUB_NAME)_recv.o

_HAL_INTFS_FILES += hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_ops.o

ifeq ($(CONFIG_USB_HCI), y)
_HAL_INTFS_FILES +=hal/efuse/$(RTL871X)/HalEfuseMask8710B_USB.o
endif

endif

########### HAL_RTL8192F #################################
ifeq ($(CONFIG_RTL8192F), y)

RTL871X = rtl8192f
ifeq ($(CONFIG_USB_HCI), y)
MODULE_NAME = 8192fu
MODULE_SUB_NAME = 8192fu
endif
ifeq ($(CONFIG_PCI_HCI), y)
MODULE_NAME = 8192fe
MODULE_SUB_NAME = 8192fe
endif
ifeq ($(CONFIG_SDIO_HCI), y)
MODULE_NAME = 8192fs
MODULE_SUB_NAME = 8192fs
endif

ccflags-y += -DCONFIG_RTL8192F

_HAL_INTFS_FILES += hal/HalPwrSeqCmd.o \
					hal/$(RTL871X)/Hal8192FPwrSeq.o\
					hal/$(RTL871X)/$(RTL871X)_sreset.o

_HAL_INTFS_FILES +=	hal/$(RTL871X)/$(RTL871X)_hal_init.o \
			hal/$(RTL871X)/$(RTL871X)_phycfg.o \
			hal/$(RTL871X)/$(RTL871X)_rf6052.o \
			hal/$(RTL871X)/$(RTL871X)_dm.o \
			hal/$(RTL871X)/$(RTL871X)_rxdesc.o \
			hal/$(RTL871X)/$(RTL871X)_cmd.o \
			hal/$(RTL871X)/hal8192f_fw.o \
			hal/$(RTL871X)/$(RTL871X)_lps_poff.o


_HAL_INTFS_FILES +=	\
			hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_halinit.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_SUB_NAME)_led.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_SUB_NAME)_xmit.o \
			hal/$(RTL871X)/$(HCI_NAME)/rtl$(MODULE_SUB_NAME)_recv.o

ifeq ($(CONFIG_PCI_HCI), y)
_HAL_INTFS_FILES += hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_ops_linux.o
else
_HAL_INTFS_FILES += hal/$(RTL871X)/$(HCI_NAME)/$(HCI_NAME)_ops.o
endif

ifeq ($(CONFIG_SDIO_HCI), y)
_HAL_INTFS_FILES += hal/efuse/$(RTL871X)/HalEfuseMask8192F_SDIO.o
endif

ifeq ($(CONFIG_USB_HCI), y)
_HAL_INTFS_FILES += hal/efuse/$(RTL871X)/HalEfuseMask8192F_USB.o
endif

ifeq ($(CONFIG_PCI_HCI), y)
_HAL_INTFS_FILES += hal/efuse/$(RTL871X)/HalEfuseMask8192F_PCIE.o
endif

ifeq ($(CONFIG_BT_COEXIST), y)
_BTC_FILES += hal/btc/halbtccommon.o \
				hal/btc/halbtc8192f.o
endif

endif

########### HAL_RTL8822C #################################
ifeq ($(CONFIG_RTL8822C), y)
RTL871X := rtl8822c
ifeq ($(CONFIG_USB_HCI), y)
ifeq ($(CONFIG_BT_COEXIST), n)
MODULE_NAME = 8812cu
else
MODULE_NAME = 88x2cu
endif
endif
ifeq ($(CONFIG_PCI_HCI), y)
MODULE_NAME = 88x2ce
endif
ifeq ($(CONFIG_SDIO_HCI), y)
MODULE_NAME = 88x2cs
endif

endif

########### HAL_RTL8814B #################################
ifeq ($(CONFIG_RTL8814B), y)
RTL871X := rtl8814b
ifeq ($(CONFIG_USB_HCI), y)
MODULE_NAME = 8814bu
endif
ifeq ($(CONFIG_PCI_HCI), y)
MODULE_NAME = 8814be
endif

endif

########### AUTO_CFG  #################################

ifeq ($(CONFIG_AUTOCFG_CP), y)

ifeq ($(CONFIG_MULTIDRV), y)
$(shell cp $(TopDIR)/autoconf_multidrv_$(HCI_NAME)_linux.h $(TopDIR)/include/autoconf.h)
else
ifeq ($(CONFIG_RTL8188E)$(CONFIG_SDIO_HCI),yy)
$(shell cp $(TopDIR)/autoconf_rtl8189e_$(HCI_NAME)_linux.h $(TopDIR)/include/autoconf.h)
else ifeq ($(CONFIG_RTL8188F)$(CONFIG_SDIO_HCI),yy)
$(shell cp $(TopDIR)/autoconf_rtl8189f_$(HCI_NAME)_linux.h $(TopDIR)/include/autoconf.h)
else ifeq ($(CONFIG_RTL8723C),y)
$(shell cp $(TopDIR)/autoconf_rtl8723c_$(HCI_NAME)_linux.h $(TopDIR)/include/autoconf.h)
else
$(shell cp $(TopDIR)/autoconf_$(RTL871X)_$(HCI_NAME)_linux.h $(TopDIR)/include/autoconf.h)
endif
endif

endif

########### END OF PATH  #################################

ifeq ($(CONFIG_AP_MODE), y)
ccflags-y += -DCONFIG_AP_MODE
endif

ifeq ($(CONFIG_P2P), y)
ccflags-y += -DCONFIG_P2P
ifneq ($(CONFIG_AP_MODE), y)
$(error "CONFIG_AP_MODE is required for CONFIG_P2P")
endif
endif

ifeq ($(CONFIG_USB_HCI), y)
ifeq ($(CONFIG_USB_AUTOSUSPEND), y)
ccflags-y += -DCONFIG_USB_AUTOSUSPEND
endif
endif

ifeq ($(CONFIG_MP_INCLUDED), y)
#MODULE_NAME := $(MODULE_NAME)_mp
ccflags-y += -DCONFIG_MP_INCLUDED
endif

ifeq ($(CONFIG_POWER_SAVING), y)
ifneq ($(CONFIG_IPS_MODE), default)
ccflags-y += -DRTW_IPS_MODE=$(CONFIG_IPS_MODE)
endif
ifneq ($(CONFIG_LPS_MODE), default)
ccflags-y += -DRTW_LPS_MODE=$(CONFIG_LPS_MODE)
endif
ifneq ($(CONFIG_WOW_LPS_MODE), default)
ccflags-y += -DRTW_WOW_LPS_MODE=$(CONFIG_WOW_LPS_MODE)
endif
ccflags-y += -DCONFIG_POWER_SAVING
endif

ifeq ($(CONFIG_HW_PWRP_DETECTION), y)
ccflags-y += -DCONFIG_HW_PWRP_DETECTION
endif

ifeq ($(CONFIG_BT_COEXIST), y)
ccflags-y += -DCONFIG_BT_COEXIST
endif

ifeq ($(CONFIG_WAPI_SUPPORT), y)
ccflags-y += -DCONFIG_WAPI_SUPPORT
rustflags-y += --cfg CONFIG_WAPI_SUPPORT
endif


ifeq ($(CONFIG_EFUSE_CONFIG_FILE), y)
ccflags-y += -DCONFIG_EFUSE_CONFIG_FILE

#EFUSE_MAP_PATH
USER_EFUSE_MAP_PATH ?=
ifneq ($(USER_EFUSE_MAP_PATH),)
ccflags-y += -DEFUSE_MAP_PATH=\"$(USER_EFUSE_MAP_PATH)\"
else ifeq ($(MODULE_NAME), 8189es)
ccflags-y += -DEFUSE_MAP_PATH=\"/system/etc/wifi/wifi_efuse_8189e.map\"
else ifeq ($(MODULE_NAME), 8723bs)
ccflags-y += -DEFUSE_MAP_PATH=\"/system/etc/wifi/wifi_efuse_8723bs.map\"
else
ccflags-y += -DEFUSE_MAP_PATH=\"/system/etc/wifi/wifi_efuse_$(MODULE_NAME).map\"
endif

#WIFIMAC_PATH
USER_WIFIMAC_PATH ?=
ifneq ($(USER_WIFIMAC_PATH),)
ccflags-y += -DWIFIMAC_PATH=\"$(USER_WIFIMAC_PATH)\"
else
ccflags-y += -DWIFIMAC_PATH=\"/data/wifimac.txt\"
endif

endif

ifeq ($(CONFIG_EXT_CLK), y)
ccflags-y += -DCONFIG_EXT_CLK
endif

ifeq ($(CONFIG_TRAFFIC_PROTECT), y)
ccflags-y += -DCONFIG_TRAFFIC_PROTECT
endif

ifeq ($(CONFIG_LOAD_PHY_PARA_FROM_FILE), y)
ccflags-y += -DCONFIG_LOAD_PHY_PARA_FROM_FILE
#ccflags-y += -DREALTEK_CONFIG_PATH_WITH_IC_NAME_FOLDER
ccflags-y += -DREALTEK_CONFIG_PATH=\"/lib/firmware/\"
endif

ifeq ($(CONFIG_TXPWR_BY_RATE), n)
ccflags-y += -DCONFIG_TXPWR_BY_RATE=0
else ifeq ($(CONFIG_TXPWR_BY_RATE), y)
ccflags-y += -DCONFIG_TXPWR_BY_RATE=1
endif
ifeq ($(CONFIG_TXPWR_BY_RATE_EN), n)
ccflags-y += -DCONFIG_TXPWR_BY_RATE_EN=0
else ifeq ($(CONFIG_TXPWR_BY_RATE_EN), y)
ccflags-y += -DCONFIG_TXPWR_BY_RATE_EN=1
else ifeq ($(CONFIG_TXPWR_BY_RATE_EN), auto)
ccflags-y += -DCONFIG_TXPWR_BY_RATE_EN=2
endif

ifeq ($(CONFIG_TXPWR_LIMIT), n)
ccflags-y += -DCONFIG_TXPWR_LIMIT=0
else ifeq ($(CONFIG_TXPWR_LIMIT), y)
ccflags-y += -DCONFIG_TXPWR_LIMIT=1
endif
ifeq ($(CONFIG_TXPWR_LIMIT_EN), n)
ccflags-y += -DCONFIG_TXPWR_LIMIT_EN=0
else ifeq ($(CONFIG_TXPWR_LIMIT_EN), y)
ccflags-y += -DCONFIG_TXPWR_LIMIT_EN=1
else ifeq ($(CONFIG_TXPWR_LIMIT_EN), auto)
ccflags-y += -DCONFIG_TXPWR_LIMIT_EN=2
endif

ifneq ($(CONFIG_RTW_CHPLAN), 0xFF)
ccflags-y += -DCONFIG_RTW_CHPLAN=$(CONFIG_RTW_CHPLAN)
endif

ifeq ($(CONFIG_CALIBRATE_TX_POWER_BY_REGULATORY), y)
ccflags-y += -DCONFIG_CALIBRATE_TX_POWER_BY_REGULATORY
endif

ifeq ($(CONFIG_CALIBRATE_TX_POWER_TO_MAX), y)
ccflags-y += -DCONFIG_CALIBRATE_TX_POWER_TO_MAX
endif

ifeq ($(CONFIG_RTW_ADAPTIVITY_EN), disable)
ccflags-y += -DCONFIG_RTW_ADAPTIVITY_EN=0
else ifeq ($(CONFIG_RTW_ADAPTIVITY_EN), enable)
ccflags-y += -DCONFIG_RTW_ADAPTIVITY_EN=1
endif

ifeq ($(CONFIG_RTW_ADAPTIVITY_MODE), normal)
ccflags-y += -DCONFIG_RTW_ADAPTIVITY_MODE=0
else ifeq ($(CONFIG_RTW_ADAPTIVITY_MODE), carrier_sense)
ccflags-y += -DCONFIG_RTW_ADAPTIVITY_MODE=1
endif

ifeq ($(CONFIG_SIGNAL_SCALE_MAPPING), y)
ccflags-y += -DCONFIG_SIGNAL_SCALE_MAPPING
endif

ifeq ($(CONFIG_80211W), y)
ccflags-y += -DCONFIG_IEEE80211W
endif

ifeq ($(CONFIG_WOWLAN), y)
ccflags-y += -DCONFIG_WOWLAN -DRTW_WAKEUP_EVENT=$(CONFIG_WAKEUP_TYPE)
ccflags-y += -DRTW_SUSPEND_TYPE=$(CONFIG_SUSPEND_TYPE)
ifeq ($(CONFIG_WOW_STA_MIX), y)
ccflags-y += -DRTW_WOW_STA_MIX
endif
ifeq ($(CONFIG_SDIO_HCI), y)
ccflags-y += -DCONFIG_RTW_SDIO_PM_KEEP_POWER
endif
endif

ifeq ($(CONFIG_WAR_OFFLOAD), y)
ccflags-y += -DCONFIG_WAR_OFFLOAD
endif
ifeq ($(CONFIG_OFFLOAD_MDNS_V4), y)
ccflags-y += -DCONFIG_OFFLOAD_MDNS_V4
endif
ifeq ($(CONFIG_OFFLOAD_MDNS_V6), y)
ccflags-y += -DCONFIG_OFFLOAD_MDNS_V6
endif

ifeq ($(CONFIG_AP_WOWLAN), y)
ccflags-y += -DCONFIG_AP_WOWLAN
ifeq ($(CONFIG_AP_MODE), n)
ccflags-y += -DCONFIG_AP_MODE
endif
ifeq ($(CONFIG_SDIO_HCI), y)
ccflags-y += -DCONFIG_RTW_SDIO_PM_KEEP_POWER
endif
endif

ifeq ($(CONFIG_P2P_WOWLAN), y)
ccflags-y += -DCONFIG_P2P_WOWLAN
endif

ifeq ($(CONFIG_LAYER2_ROAMING), y)
ccflags-y += -DCONFIG_LAYER2_ROAMING -DCONFIG_ROAMING_FLAG=$(CONFIG_ROAMING_FLAG)
endif

ifeq ($(CONFIG_PNO_SUPPORT), y)
ccflags-y += -DCONFIG_PNO_SUPPORT
ifeq ($(CONFIG_PNO_SET_DEBUG), y)
ccflags-y += -DCONFIG_PNO_SET_DEBUG
endif
endif

ifeq ($(CONFIG_GPIO_API), y)
ccflags-y += -DCONFIG_GPIO_API
endif
ifeq ($(CONFIG_TSF_RESET_OFFLOAD), y)
ccflags-y += -DCONFIG_TSF_RESET_OFFLOAD
endif
ifeq ($(CONFIG_GPIO_WAKEUP), y)
ccflags-y += -DCONFIG_GPIO_WAKEUP
ifeq ($(CONFIG_ONE_PIN_GPIO), y)
ccflags-y += -DCONFIG_RTW_ONE_PIN_GPIO
endif
ifeq ($(CONFIG_HIGH_ACTIVE_DEV2HST), y)
ccflags-y += -DHIGH_ACTIVE_DEV2HST=1
else
ccflags-y += -DHIGH_ACTIVE_DEV2HST=0
endif
endif

ifeq ($(CONFIG_HIGH_ACTIVE_HST2DEV), y)
ccflags-y += -DHIGH_ACTIVE_HST2DEV=1
else
ccflags-y += -DHIGH_ACTIVE_HST2DEV=0
endif

ifneq ($(CONFIG_WAKEUP_GPIO_IDX), default)
ccflags-y += -DWAKEUP_GPIO_IDX=$(CONFIG_WAKEUP_GPIO_IDX)
endif

ifeq ($(CONFIG_RTW_SDIO_PM_KEEP_POWER), y)
ifeq ($(CONFIG_SDIO_HCI), y)
ccflags-y += -DCONFIG_RTW_SDIO_PM_KEEP_POWER
endif
endif

ifeq ($(CONFIG_REDUCE_TX_CPU_LOADING), y)
ccflags-y += -DCONFIG_REDUCE_TX_CPU_LOADING
endif

ifeq ($(CONFIG_BR_EXT), y)
BR_NAME = br0
ccflags-y += -DCONFIG_BR_EXT
ccflags-y += '-DCONFIG_BR_EXT_BRNAME="'$(BR_NAME)'"'
endif


ifeq ($(CONFIG_TDLS), y)
ccflags-y += -DCONFIG_TDLS
endif

ifeq ($(CONFIG_WIFI_MONITOR), y)
ccflags-y += -DCONFIG_WIFI_MONITOR
endif

ifeq ($(CONFIG_MCC_MODE), y)
ccflags-y += -DCONFIG_MCC_MODE
endif

ifeq ($(CONFIG_RTW_NAPI), y)
ccflags-y += -DCONFIG_RTW_NAPI
endif

ifeq ($(CONFIG_RTW_GRO), y)
ccflags-y += -DCONFIG_RTW_GRO
endif

ifeq ($(CONFIG_RTW_REPEATER_SON), y)
ccflags-y += -DCONFIG_RTW_REPEATER_SON
endif

ifeq ($(CONFIG_RTW_IPCAM_APPLICATION), y)
ccflags-y += -DCONFIG_RTW_IPCAM_APPLICATION
ifeq ($(CONFIG_WIFI_MONITOR), n)
ccflags-y += -DCONFIG_WIFI_MONITOR
endif
endif

ifeq ($(CONFIG_RTW_NETIF_SG), y)
ccflags-y += -DCONFIG_RTW_NETIF_SG
endif

ifeq ($(CONFIG_ICMP_VOQ), y)
ccflags-y += -DCONFIG_ICMP_VOQ
endif

ifeq ($(CONFIG_IP_R_MONITOR), y)
ccflags-y += -DCONFIG_IP_R_MONITOR
endif

ifeq ($(CONFIG_MP_VHT_HW_TX_MODE), y)
ccflags-y += -DCONFIG_MP_VHT_HW_TX_MODE
ifeq ($(CONFIG_PLATFORM_I386_PC), y)
## For I386 X86 ToolChain use Hardware FLOATING
ccflags-y += -mhard-float
else
## For ARM ToolChain use Hardware FLOATING
ccflags-y += -mfloat-abi=hard
endif
endif

ifeq ($(CONFIG_APPEND_VENDOR_IE_ENABLE), y)
ccflags-y += -DCONFIG_APPEND_VENDOR_IE_ENABLE
endif

ifeq ($(CONFIG_RTW_DEBUG), y)
ccflags-y += -DCONFIG_RTW_DEBUG
ccflags-y += -DRTW_LOG_LEVEL=$(CONFIG_RTW_LOG_LEVEL)
endif

ifeq ($(CONFIG_PROC_DEBUG), y)
ccflags-y += -DCONFIG_PROC_DEBUG
endif

ifeq ($(CONFIG_RTW_UP_MAPPING_RULE), dscp)
ccflags-y += -DCONFIG_RTW_UP_MAPPING_RULE=1
rustflags-y += --cfg rtw_up_mapping_dscp
else
ccflags-y += -DCONFIG_RTW_UP_MAPPING_RULE=0
endif

ccflags-y += -DDM_ODM_SUPPORT_TYPE=0x04

ifeq ($(CONFIG_RTW_MBO), y)
ccflags-y += -DCONFIG_RTW_MBO -DCONFIG_RTW_WNM -DCONFIG_RTW_BTM_ROAM
ccflags-y += -DCONFIG_RTW_80211R
CONFIG_RTW_80211K := y
endif

# Match C #ifdef CONFIG_RTW_80211K when enabled via headers (autoconf.h or drv_conf.h).
_autoconf_has_80211k := $(shell grep -E '^[[:space:]]*#define[[:space:]]+CONFIG_RTW_80211K' $(src)/include/autoconf.h 2>/dev/null)
_autoconf_has_multi_ap := $(shell grep -E '^[[:space:]]*#define[[:space:]]+CONFIG_RTW_MULTI_AP' $(src)/include/autoconf.h 2>/dev/null)
_skip_80211k_cflag :=
ifneq ($(_autoconf_has_80211k),)
CONFIG_RTW_80211K := y
_skip_80211k_cflag := y
endif
ifneq ($(_autoconf_has_multi_ap),)
CONFIG_RTW_80211K := y
_skip_80211k_cflag := y
endif
ifneq ($(filter -DCONFIG_RTW_MULTI_AP,$(USER_EXTRA_CFLAGS)),)
CONFIG_RTW_80211K := y
_skip_80211k_cflag := y
endif

ifneq ($(filter -DCONFIG_RTW_80211K,$(USER_EXTRA_CFLAGS)),)
CONFIG_RTW_80211K := y
endif

ifeq ($(CONFIG_RTW_80211K), y)
ifeq ($(_skip_80211k_cflag),)
ccflags-y += -DCONFIG_RTW_80211K
endif
endif

ifeq ($(CONFIG_RTW_IOCTL_SET_COUNTRY), y)
ccflags-y += -DCONFIG_RTW_IOCTL_SET_COUNTRY
endif

ifeq ($(CONFIG_PLATFORM_I386_PC), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT

SUBARCH := $(shell uname -m | sed -e 's/i.86/i386/;s/armv7l/arm/;s/aarch64/arm64/;s/riscv64/riscv/')
ARCH ?= $(SUBARCH)
CROSS_COMPILE ?=
KVER  := $(shell uname -r)
KSRC := /lib/modules/$(KVER)/build
MODDESTDIR := /lib/modules/$(KVER)/kernel/drivers/net/wireless/
INSTALL_PREFIX :=
STAGINGMODDIR := /lib/modules/$(KVER)/kernel/drivers/staging
endif

ifeq ($(CONFIG_PLATFORM_NV_TK1), y)
ccflags-y += -DCONFIG_PLATFORM_NV_TK1
ccflags-y += -DCONFIG_LITTLE_ENDIAN
# default setting for Android 4.1, 4.2
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DCONFIG_P2P_IPS -DCONFIG_PLATFORM_ANDROID
# Enable this for Android 5.0
ccflags-y += -DCONFIG_RADIO_WORK
ccflags-y += -DRTW_VENDOR_EXT_SUPPORT
ccflags-y += -DRTW_ENABLE_WIFI_CONTROL_FUNC
ARCH ?= arm

CROSS_COMPILE := /mnt/newdisk/android_sdk/nvidia_tk1/android_L/prebuilts/gcc/linux-x86/arm/arm-eabi-4.8/bin/arm-eabi-
KSRC :=/mnt/newdisk/android_sdk/nvidia_tk1/android_L/out/target/product/shieldtablet/obj/KERNEL/
MODULE_NAME = wlan
endif

ifeq ($(CONFIG_PLATFORM_NV_TK1_UBUNTU), y)
ccflags-y += -DCONFIG_PLATFORM_NV_TK1
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT

ARCH ?= arm

CROSS_COMPILE ?=
KVER := $(shell uname -r)
KSRC := /lib/modules/$(KVER)/build
MODDESTDIR := /lib/modules/$(KVER)/kernel/drivers/net/wireless/
INSTALL_PREFIX :=
endif

ifeq ($(CONFIG_PLATFORM_ACTIONS_ATM702X), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN -DCONFIG_PLATFORM_ANDROID -DCONFIG_PLATFORM_ACTIONS_ATM702X
#ARCH := arm
ARCH := $(R_ARCH)
#CROSS_COMPILE := arm-none-linux-gnueabi-
CROSS_COMPILE := $(R_CROSS_COMPILE)
KVER:= 3.4.0
#KSRC := ../../../../build/out/kernel
KSRC := $(KERNEL_BUILD_PATH)
MODULE_NAME :=wlan
endif


ifeq ($(CONFIG_PLATFORM_ACTIONS_ATM705X), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
#ccflags-y += -DRTW_ENABLE_WIFI_CONTROL_FUNC
# default setting for Android 4.1, 4.2, 4.3, 4.4
ccflags-y += -DCONFIG_PLATFORM_ACTIONS_ATM705X
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT

# Enable this for Android 5.0
ccflags-y += -DCONFIG_RADIO_WORK

ifeq ($(CONFIG_SDIO_HCI), y)
ccflags-y += -DCONFIG_PLATFORM_OPS
_PLATFORM_FILES += platform/platform_arm_act_sdio.o
endif

ARCH := arm
CROSS_COMPILE := /opt/arm-2011.09/bin/arm-none-linux-gnueabi-
KSRC := /home/android_sdk/Action-semi/705a_android_L/android/kernel
endif

ifeq ($(CONFIG_PLATFORM_ARM_SUN50IW1P1), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ccflags-y += -DCONFIG_PLATFORM_ARM_SUN50IW1P1
ccflags-y += -DCONFIG_TRAFFIC_PROTECT
# default setting for Android 4.1, 4.2
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT
ccflags-y += -DCONFIG_RESUME_IN_WORKQUEUE
ccflags-y += -DCONFIG_PLATFORM_OPS

# Enable this for Android 5.0
ccflags-y += -DCONFIG_RADIO_WORK

ifeq ($(CONFIG_USB_HCI), y)
ccflags-y += -DCONFIG_USE_USB_BUFFER_ALLOC_TX
_PLATFORM_FILES += platform/platform_ARM_SUNxI_usb.o
endif
ifeq ($(CONFIG_SDIO_HCI), y)
_PLATFORM_FILES += platform/platform_ARM_SUN50IW1P1_sdio.o
endif

ARCH := arm64
# ===Cross compile setting for Android 5.1(64) SDK ===
CROSS_COMPILE := /home/android_sdk/Allwinner/a64/android-51/lichee/out/sun50iw1p1/android/common/buildroot/external-toolchain/bin/aarch64-linux-gnu-
KSRC :=/home/android_sdk/Allwinner/a64/android-51/lichee/linux-3.10/
endif

ifeq ($(CONFIG_PLATFORM_TI_AM3517), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN -DCONFIG_PLATFORM_ANDROID -DCONFIG_PLATFORM_SHUTTLE
CROSS_COMPILE := arm-eabi-
KSRC := $(shell pwd)/../../../Android/kernel
ARCH := arm
endif

ifeq ($(CONFIG_PLATFORM_MSTAR_TITANIA12), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN -DCONFIG_PLATFORM_MSTAR -DCONFIG_PLATFORM_MSTAR_TITANIA12
ARCH:=mips
CROSS_COMPILE:= /usr/src/Mstar_kernel/mips-4.3/bin/mips-linux-gnu-
KVER:= 2.6.28.9
KSRC:= /usr/src/Mstar_kernel/2.6.28.9/
endif

ifeq ($(CONFIG_PLATFORM_MSTAR), y)
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ccflags-y += -DCONFIG_PLATFORM_MSTAR
ccflags-y += -DCONFIG_PLATFORM_MSTAR_HIGH
ifeq ($(CONFIG_USB_HCI), y)
ccflags-y += -DCONFIG_USE_USB_BUFFER_ALLOC_TX -DCONFIG_FIX_NR_BULKIN_BUFFER
endif
ARCH:=arm
CROSS_COMPILE:= /usr/src/bin/arm-none-linux-gnueabi-
KVER:= 3.1.10
KSRC:= /usr/src/Mstar_kernel/3.1.10/
endif

ifeq ($(CONFIG_PLATFORM_ANDROID_X86), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
SUBARCH := $(shell uname -m | sed -e s/i.86/i386/)
ARCH := $(SUBARCH)
CROSS_COMPILE := /media/DATA-2/android-x86/ics-x86_20120130/prebuilt/linux-x86/toolchain/i686-unknown-linux-gnu-4.2.1/bin/i686-unknown-linux-gnu-
KSRC := /media/DATA-2/android-x86/ics-x86_20120130/out/target/product/generic_x86/obj/kernel
MODULE_NAME :=wlan
endif

ifeq ($(CONFIG_PLATFORM_ANDROID_INTEL_X86), y)
ccflags-y += -DCONFIG_PLATFORM_ANDROID_INTEL_X86
ccflags-y += -DCONFIG_PLATFORM_INTEL_BYT
ccflags-y += -DCONFIG_LITTLE_ENDIAN -DCONFIG_PLATFORM_ANDROID
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT
ccflags-y += -DCONFIG_SKIP_SIGNAL_SCALE_MAPPING
ifeq ($(CONFIG_SDIO_HCI), y)
ccflags-y += -DCONFIG_RESUME_IN_WORKQUEUE
endif
endif

ifeq ($(CONFIG_PLATFORM_JB_X86), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT
SUBARCH := $(shell uname -m | sed -e s/i.86/i386/)
ARCH := $(SUBARCH)
CROSS_COMPILE := /home/android_sdk/android-x86_JB/prebuilts/gcc/linux-x86/x86/i686-linux-android-4.7/bin/i686-linux-android-
KSRC := /home/android_sdk/android-x86_JB/out/target/product/x86/obj/kernel/
MODULE_NAME :=wlan
endif

ifeq ($(CONFIG_PLATFORM_ARM_PXA2XX), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ARCH := arm
CROSS_COMPILE := arm-none-linux-gnueabi-
KVER  := 2.6.34.1
KSRC ?= /usr/src/linux-2.6.34.1
endif

ifeq ($(CONFIG_PLATFORM_ARM_S3C2K4), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ARCH := arm
CROSS_COMPILE := arm-linux-
KVER  := 2.6.24.7_$(ARCH)
KSRC := /usr/src/kernels/linux-$(KVER)
endif

ifeq ($(CONFIG_PLATFORM_ARM_S3C6K4), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ARCH := arm
CROSS_COMPILE := arm-none-linux-gnueabi-
KVER  := 2.6.34.1
KSRC ?= /usr/src/linux-2.6.34.1
endif

ifeq ($(CONFIG_PLATFORM_RTD2880B), y)
ccflags-y += -DCONFIG_BIG_ENDIAN -DCONFIG_PLATFORM_RTD2880B
ARCH:=
CROSS_COMPILE:=
KVER:=
KSRC:=
endif

ifeq ($(CONFIG_PLATFORM_MIPS_RMI), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ARCH:=mips
CROSS_COMPILE:=mipsisa32r2-uclibc-
KVER:=
KSRC:= /root/work/kernel_realtek
endif

ifeq ($(CONFIG_PLATFORM_MIPS_PLM), y)
ccflags-y += -DCONFIG_BIG_ENDIAN
ARCH:=mips
CROSS_COMPILE:=mipsisa32r2-uclibc-
KVER:=
KSRC:= /root/work/kernel_realtek
endif

ifeq ($(CONFIG_PLATFORM_MSTAR389), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN -DCONFIG_PLATFORM_MSTAR389
ARCH:=mips
CROSS_COMPILE:= mips-linux-gnu-
KVER:= 2.6.28.10
KSRC:= /home/mstar/mstar_linux/2.6.28.9/
endif

ifeq ($(CONFIG_PLATFORM_MIPS_AR9132), y)
ccflags-y += -DCONFIG_BIG_ENDIAN
ARCH := mips
CROSS_COMPILE := mips-openwrt-linux-
KSRC := /home/alex/test_openwrt/tmp/linux-2.6.30.9
endif

ifeq ($(CONFIG_PLATFORM_DMP_PHILIPS), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN -DRTK_DMP_PLATFORM
ARCH := mips
#CROSS_COMPILE:=/usr/local/msdk-4.3.6-mips-EL-2.6.12.6-0.9.30.3/bin/mipsel-linux-
CROSS_COMPILE:=/usr/local/toolchain_mipsel/bin/mipsel-linux-
KSRC ?=/usr/local/Jupiter/linux-2.6.12
endif

ifeq ($(CONFIG_PLATFORM_RTK_DMP), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN -DRTK_DMP_PLATFORM  -DCONFIG_WIRELESS_EXT
ccflags-y += -DCONFIG_PLATFORM_OPS
ifeq ($(CONFIG_USB_HCI), y)
_PLATFORM_FILES += platform/platform_RTK_DMP_usb.o
endif
ARCH:=mips
CROSS_COMPILE:=mipsel-linux-
KVER:=
KSRC ?= /usr/src/DMP_Kernel/jupiter/linux-2.6.12
endif

ifeq ($(CONFIG_PLATFORM_MT53XX), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN -DCONFIG_PLATFORM_MT53XX
ARCH:= arm
CROSS_COMPILE:= arm11_mtk_le-
KVER:= 2.6.27
KSRC?= /proj/mtk00802/BD_Compare/BDP/Dev/BDP_V301/BDP_Linux/linux-2.6.27
endif

ifeq ($(CONFIG_PLATFORM_ARM_MX51_241H), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN -DCONFIG_WISTRON_PLATFORM
ARCH := arm
CROSS_COMPILE := /opt/freescale/usr/local/gcc-4.1.2-glibc-2.5-nptl-3/arm-none-linux-gnueabi/bin/arm-none-linux-gnueabi-
KVER  := 2.6.31
KSRC ?= /lib/modules/2.6.31-770-g0e46b52/source
endif

ifeq ($(CONFIG_PLATFORM_FS_MX61), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ARCH := arm
CROSS_COMPILE := /home/share/CusEnv/FreeScale/arm-eabi-4.4.3/bin/arm-eabi-
KSRC ?= /home/share/CusEnv/FreeScale/FS_kernel_env
endif



ifeq ($(CONFIG_PLATFORM_ACTIONS_ATJ227X), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN -DCONFIG_PLATFORM_ACTIONS_ATJ227X
ARCH := mips
CROSS_COMPILE := /home/cnsd4/project/actions/tools-2.6.27/bin/mipsel-linux-gnu-
KVER  := 2.6.27
KSRC := /home/cnsd4/project/actions/linux-2.6.27.28
endif

ifeq ($(CONFIG_PLATFORM_TI_DM365), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN -DCONFIG_PLATFORM_TI_DM365
ccflags-y += -DCONFIG_USE_USB_BUFFER_ALLOC_RX
ccflags-y += -DCONFIG_SINGLE_XMIT_BUF -DCONFIG_SINGLE_RECV_BUF
ARCH := arm
#CROSS_COMPILE := /home/cnsd4/Appro/mv_pro_5.0/montavista/pro/devkit/arm/v5t_le/bin/arm_v5t_le-
#KSRC := /home/cnsd4/Appro/mv_pro_5.0/montavista/pro/devkit/lsp/ti-davinci/linux-dm365
CROSS_COMPILE := /opt/montavista/pro5.0/devkit/arm/v5t_le/bin/arm-linux-
KSRC:= /home/vivotek/lsp/DM365/kernel_platform/kernel/linux-2.6.18
KERNELOUTPUT := ${PRODUCTDIR}/tmp
KVER  := 2.6.18
endif

ifeq ($(CONFIG_PLATFORM_MOZART), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN -DCONFIG_PLATFORM_MOZART
ARCH := arm
CROSS_COMPILE := /home/vivotek/lsp/mozart3v2/Mozart3e_Toolchain/build_arm_nofpu/usr/bin/arm-linux-
KVER  := $(shell uname -r)
KSRC:= /opt/Vivotek/lsp/mozart3v2/kernel_platform/kernel/mozart_kernel-1.17
KERNELOUTPUT := /home/pink/sample/ODM/IP8136W-VINT/tmp/kernel
endif

ifeq ($(CONFIG_PLATFORM_TEGRA3_CARDHU), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
# default setting for Android 4.1, 4.2
ccflags-y += -DRTW_ENABLE_WIFI_CONTROL_FUNC
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT
ARCH := arm
CROSS_COMPILE := /home/android_sdk/nvidia/tegra-16r3-partner-android-4.1_20120723/prebuilt/linux-x86/toolchain/arm-eabi-4.4.3/bin/arm-eabi-
KSRC := /home/android_sdk/nvidia/tegra-16r3-partner-android-4.1_20120723/out/target/product/cardhu/obj/KERNEL
MODULE_NAME := wlan
endif

ifeq ($(CONFIG_PLATFORM_TEGRA4_DALMORE), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
# default setting for Android 4.1, 4.2
ccflags-y += -DRTW_ENABLE_WIFI_CONTROL_FUNC
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT
ARCH := arm
CROSS_COMPILE := /home/android_sdk/nvidia/tegra-17r9-partner-android-4.2-dalmore_20130131/prebuilts/gcc/linux-x86/arm/arm-eabi-4.6/bin/arm-eabi-
KSRC := /home/android_sdk/nvidia/tegra-17r9-partner-android-4.2-dalmore_20130131/out/target/product/dalmore/obj/KERNEL
MODULE_NAME := wlan
endif

ifeq ($(CONFIG_PLATFORM_ARM_TCC8900), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ARCH := arm
CROSS_COMPILE := /home/android_sdk/Telechips/SDK_2304_20110613/prebuilt/linux-x86/toolchain/arm-eabi-4.4.3/bin/arm-eabi-
KSRC := /home/android_sdk/Telechips/SDK_2304_20110613/kernel
MODULE_NAME := wlan
endif

ifeq ($(CONFIG_PLATFORM_ARM_TCC8920), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ARCH := arm
CROSS_COMPILE := /home/android_sdk/Telechips/v12.06_r1-tcc-android-4.0.4/prebuilt/linux-x86/toolchain/arm-eabi-4.4.3/bin/arm-eabi-
KSRC := /home/android_sdk/Telechips/v12.06_r1-tcc-android-4.0.4/kernel
MODULE_NAME := wlan
endif

ifeq ($(CONFIG_PLATFORM_ARM_TCC8920_JB42), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
# default setting for Android 4.1, 4.2
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT
ARCH := arm
CROSS_COMPILE := /home/android_sdk/Telechips/v13.03_r1-tcc-android-4.2.2_ds_patched/prebuilts/gcc/linux-x86/arm/arm-eabi-4.6/bin/arm-eabi-
KSRC := /home/android_sdk/Telechips/v13.03_r1-tcc-android-4.2.2_ds_patched/kernel
MODULE_NAME := wlan
endif

ifeq ($(CONFIG_PLATFORM_ARM_RK2818), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN -DCONFIG_PLATFORM_ANDROID -DCONFIG_PLATFORM_ROCKCHIPS
ARCH := arm
CROSS_COMPILE := /usr/src/release_fae_version/toolchain/arm-eabi-4.4.0/bin/arm-eabi-
KSRC := /usr/src/release_fae_version/kernel25_A7_281x
MODULE_NAME := wlan
endif

ifeq ($(CONFIG_PLATFORM_ARM_RK3188), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN -DCONFIG_PLATFORM_ANDROID -DCONFIG_PLATFORM_ROCKCHIPS
# default setting for Android 4.1, 4.2, 4.3, 4.4
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT
ccflags-y += -DCONFIG_CONCURRENT_MODE
# default setting for Power control
ccflags-y += -DRTW_ENABLE_WIFI_CONTROL_FUNC
ifeq ($(CONFIG_SDIO_HCI), y)
ccflags-y += -DRTW_SUPPORT_PLATFORM_SHUTDOWN
endif
# default setting for Special function
ARCH := arm
CROSS_COMPILE := /home/android_sdk/Rockchip/Rk3188/prebuilts/gcc/linux-x86/arm/arm-eabi-4.6/bin/arm-eabi-
KSRC := /home/android_sdk/Rockchip/Rk3188/kernel
MODULE_NAME := wlan
endif

ifeq ($(CONFIG_PLATFORM_ARM_RK3066), y)
ccflags-y += -DCONFIG_PLATFORM_ARM_RK3066
ccflags-y += -DRTW_ENABLE_WIFI_CONTROL_FUNC
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DCONFIG_IOCTL_CFG80211
ifeq ($(CONFIG_SDIO_HCI), y)
ccflags-y += -DRTW_SUPPORT_PLATFORM_SHUTDOWN
endif
ccflags-y += -fno-pic
ARCH := arm
CROSS_COMPILE := /home/android_sdk/Rockchip/rk3066_20130607/prebuilts/gcc/linux-x86/arm/arm-linux-androideabi-4.6/bin/arm-linux-androideabi-
#CROSS_COMPILE := /home/android_sdk/Rockchip/Rk3066sdk/prebuilts/gcc/linux-x86/arm/arm-linux-androideabi-4.6/bin/arm-linux-androideabi-
KSRC := /home/android_sdk/Rockchip/Rk3066sdk/kernel
MODULE_NAME :=wlan
endif

ifeq ($(CONFIG_PLATFORM_ARM_URBETTER), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN #-DCONFIG_MINIMAL_MEMORY_USAGE
ARCH := arm
CROSS_COMPILE := /media/DATA-1/urbetter/arm-2009q3/bin/arm-none-linux-gnueabi-
KSRC := /media/DATA-1/urbetter/ics-urbetter/kernel
MODULE_NAME := wlan
endif

ifeq ($(CONFIG_PLATFORM_ARM_TI_PANDA), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN #-DCONFIG_MINIMAL_MEMORY_USAGE
ARCH := arm
#CROSS_COMPILE := /media/DATA-1/aosp/ics-aosp_20111227/prebuilt/linux-x86/toolchain/arm-eabi-4.4.3/bin/arm-eabi-
#KSRC := /media/DATA-1/aosp/android-omap-panda-3.0_20120104
CROSS_COMPILE := /media/DATA-1/android-4.0/prebuilt/linux-x86/toolchain/arm-eabi-4.4.3/bin/arm-eabi-
KSRC := /media/DATA-1/android-4.0/panda_kernel/omap
MODULE_NAME := wlan
endif

ifeq ($(CONFIG_PLATFORM_MIPS_JZ4760), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN -DCONFIG_MINIMAL_MEMORY_USAGE
ARCH ?= mips
CROSS_COMPILE ?= /mnt/sdb5/Ingenic/Umido/mips-4.3/bin/mips-linux-gnu-
KSRC ?= /mnt/sdb5/Ingenic/Umido/kernel
endif

ifeq ($(CONFIG_PLATFORM_SZEBOOK), y)
ccflags-y += -DCONFIG_BIG_ENDIAN
ARCH:=arm
CROSS_COMPILE:=/opt/crosstool2/bin/armeb-unknown-linux-gnueabi-
KVER:= 2.6.31.6
KSRC:= ../code/linux-2.6.31.6-2020/
endif

ifeq ($(CONFIG_PLATFORM_ARM_SUNxI), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ccflags-y += -DCONFIG_PLATFORM_ARM_SUNxI
# default setting for Android 4.1, 4.2
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT

ccflags-y += -DCONFIG_PLATFORM_OPS
ifeq ($(CONFIG_USB_HCI), y)
ccflags-y += -DCONFIG_USE_USB_BUFFER_ALLOC_TX
_PLATFORM_FILES += platform/platform_ARM_SUNxI_usb.o
endif
ifeq ($(CONFIG_SDIO_HCI), y)
# default setting for A10-EVB mmc0
#ccflags-y += -DCONFIG_WITS_EVB_V13
_PLATFORM_FILES += platform/platform_ARM_SUNxI_sdio.o
endif

ARCH := arm
#CROSS_COMPILE := arm-none-linux-gnueabi-
CROSS_COMPILE=/home/android_sdk/Allwinner/a10/android-jb42/lichee-jb42/buildroot/output/external-toolchain/bin/arm-none-linux-gnueabi-
KVER  := 3.0.8
#KSRC:= ../lichee/linux-3.0/
KSRC=/home/android_sdk/Allwinner/a10/android-jb42/lichee-jb42/linux-3.0
endif

ifeq ($(CONFIG_PLATFORM_ARM_SUN6I), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ccflags-y += -DCONFIG_PLATFORM_ARM_SUN6I
ccflags-y += -DCONFIG_TRAFFIC_PROTECT
# default setting for Android 4.1, 4.2, 4.3, 4.4
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT
ccflags-y +=  -DCONFIG_QOS_OPTIMIZATION

ccflags-y += -DCONFIG_PLATFORM_OPS
ifeq ($(CONFIG_USB_HCI), y)
ccflags-y += -DCONFIG_USE_USB_BUFFER_ALLOC_TX
_PLATFORM_FILES += platform/platform_ARM_SUNxI_usb.o
endif
ifeq ($(CONFIG_SDIO_HCI), y)
# default setting for A31-EVB mmc0
ccflags-y += -DCONFIG_A31_EVB
_PLATFORM_FILES += platform/platform_ARM_SUNnI_sdio.o
endif

ARCH := arm
#Android-JB42
#CROSS_COMPILE := /home/android_sdk/Allwinner/a31/android-jb42/lichee/buildroot/output/external-toolchain/bin/arm-linux-gnueabi-
#KSRC :=/home/android_sdk/Allwinner/a31/android-jb42/lichee/linux-3.3
#ifeq ($(CONFIG_USB_HCI), y)
#MODULE_NAME := 8188eu_sw
#endif
# ==== Cross compile setting for kitkat-a3x_v4.5 =====
CROSS_COMPILE := /home/android_sdk/Allwinner/a31/kitkat-a3x_v4.5/lichee/buildroot/output/external-toolchain/bin/arm-linux-gnueabi-
KSRC :=/home/android_sdk/Allwinner/a31/kitkat-a3x_v4.5/lichee/linux-3.3
endif

ifeq ($(CONFIG_PLATFORM_ARM_SUN7I), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ccflags-y += -DCONFIG_PLATFORM_ARM_SUN7I
ccflags-y += -DCONFIG_TRAFFIC_PROTECT
# default setting for Android 4.1, 4.2, 4.3, 4.4
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT
ccflags-y +=  -DCONFIG_QOS_OPTIMIZATION

ccflags-y += -DCONFIG_PLATFORM_OPS
ifeq ($(CONFIG_USB_HCI), y)
ccflags-y += -DCONFIG_USE_USB_BUFFER_ALLOC_TX
_PLATFORM_FILES += platform/platform_ARM_SUNxI_usb.o
endif
ifeq ($(CONFIG_SDIO_HCI), y)
_PLATFORM_FILES += platform/platform_ARM_SUNnI_sdio.o
endif

ARCH := arm
# ===Cross compile setting for Android 4.2 SDK ===
#CROSS_COMPILE := /home/android_sdk/Allwinner/a20_evb/lichee/out/android/common/buildroot/external-toolchain/bin/arm-linux-gnueabi-
#KSRC := /home/android_sdk/Allwinner/a20_evb/lichee/linux-3.3
# ==== Cross compile setting for Android 4.3 SDK =====
#CROSS_COMPILE := /home/android_sdk/Allwinner/a20/android-jb43/lichee/out/android/common/buildroot/external-toolchain/bin/arm-linux-gnueabi-
#KSRC := /home/android_sdk/Allwinner/a20/android-jb43/lichee/linux-3.4
# ==== Cross compile setting for kitkat-a20_v4.4 =====
CROSS_COMPILE := /home/android_sdk/Allwinner/a20/kitkat-a20_v4.4/lichee/out/android/common/buildroot/external-toolchain/bin/arm-linux-gnueabi-
KSRC := /home/android_sdk/Allwinner/a20/kitkat-a20_v4.4/lichee/linux-3.4
endif

ifeq ($(CONFIG_PLATFORM_ARM_SUN8I_W3P1), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ccflags-y += -DCONFIG_PLATFORM_ARM_SUN8I
ccflags-y += -DCONFIG_PLATFORM_ARM_SUN8I_W3P1
ccflags-y += -DCONFIG_TRAFFIC_PROTECT
# default setting for Android 4.1, 4.2
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT

ccflags-y += -DCONFIG_PLATFORM_OPS
ifeq ($(CONFIG_USB_HCI), y)
ccflags-y += -DCONFIG_USE_USB_BUFFER_ALLOC_TX
_PLATFORM_FILES += platform/platform_ARM_SUNxI_usb.o
endif
ifeq ($(CONFIG_SDIO_HCI), y)
_PLATFORM_FILES += platform/platform_ARM_SUNnI_sdio.o
endif

ARCH := arm
# ===Cross compile setting for Android 4.2 SDK ===
#CROSS_COMPILE := /home/android_sdk/Allwinner/a23/android-jb42/lichee/out/android/common/buildroot/external-toolchain/bin/arm-linux-gnueabi-
#KSRC :=/home/android_sdk/Allwinner/a23/android-jb42/lichee/linux-3.4
# ===Cross compile setting for Android 4.4 SDK ===
CROSS_COMPILE := /home/android_sdk/Allwinner/a23/android-kk44/lichee/out/android/common/buildroot/external-toolchain/bin/arm-linux-gnueabi-
KSRC :=/home/android_sdk/Allwinner/a23/android-kk44/lichee/linux-3.4
endif

ifeq ($(CONFIG_PLATFORM_ARM_SUN8I_W5P1), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ccflags-y += -DCONFIG_PLATFORM_ARM_SUN8I
ccflags-y += -DCONFIG_PLATFORM_ARM_SUN8I_W5P1
ccflags-y += -DCONFIG_TRAFFIC_PROTECT
# default setting for Android 4.1, 4.2
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT

# Enable this for Android 5.0
ccflags-y += -DCONFIG_RADIO_WORK

ccflags-y += -DCONFIG_PLATFORM_OPS
ifeq ($(CONFIG_USB_HCI), y)
ccflags-y += -DCONFIG_USE_USB_BUFFER_ALLOC_TX
_PLATFORM_FILES += platform/platform_ARM_SUNxI_usb.o
endif
ifeq ($(CONFIG_SDIO_HCI), y)
_PLATFORM_FILES += platform/platform_ARM_SUNnI_sdio.o
endif

ARCH := arm
# ===Cross compile setting for Android L SDK ===
CROSS_COMPILE := /home/android_sdk/Allwinner/a33/android-L/lichee/out/sun8iw5p1/android/common/buildroot/external-toolchain/bin/arm-linux-gnueabi-
KSRC :=/home/android_sdk/Allwinner/a33/android-L/lichee/linux-3.4
endif

ifeq ($(CONFIG_PLATFORM_ACTIONS_ATV5201), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN -DCONFIG_PLATFORM_ACTIONS_ATV5201
ccflags-y += -DCONFIG_SDIO_DISABLE_RXFIFO_POLLING_LOOP
ARCH := mips
CROSS_COMPILE := mipsel-linux-gnu-
KVER  := $(KERNEL_VER)
KSRC:= $(CFGDIR)/../../kernel/linux-$(KERNEL_VER)
endif

ifeq ($(CONFIG_PLATFORM_ARM_RTD299X), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT
ifeq ($(CONFIG_ANDROID), y)
# Enable this for Android 5.0
ccflags-y += -DCONFIG_RADIO_WORK
endif
#ARCH, CROSS_COMPILE, KSRC,and  MODDESTDIR are provided by external makefile
INSTALL_PREFIX :=
MODULE_NAME := wlan
endif

ifeq ($(CONFIG_PLATFORM_ARM_RTD299X_LG), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DRTW_P2P_GROUP_INTERFACE=1
ccflags-y += -DCONFIG_IFACE_NUMBER=3
#ccflags-y += -DCONFIG_FIX_HWPORT
ccflags-y += -DLGE_PRIVATE
ccflags-y += -DPURE_SUPPLICANT
ccflags-y += -DCONFIG_CUSTOMIZED_COUNTRY_CHPLAN_MAP -DCONFIG_RTW_IOCTL_SET_COUNTRY
ccflags-y += -DDBG_RX_DFRAME_RAW_DATA
ccflags-y += -DRTW_REDUCE_SCAN_SWITCH_CH_TIME
ARCH ?= arm
KVER ?=

ifneq ($(PLATFORM), WEBOS)
$(info PLATFORM is empty)
CROSS_COMPILE ?= /mnt/newdisk/LGE/arm-lg115x-linux-gnueabi-4.8-2016.03-x86_64/bin/arm-lg115x-linux-gnueabi-
KSRC ?= /mnt/newdisk/LGE/linux-rockhopper_k3lp_drd4tv_423
endif

CROSS_COMPILE ?=
KSRC ?= $(LINUX_SRC)
INSTALL_PREFIX ?=
endif

ifeq ($(CONFIG_PLATFORM_HISILICON), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN -DCONFIG_PLATFORM_HISILICON
ifeq ($(SUPPORT_CONCURRENT),y)
ccflags-y += -DCONFIG_CONCURRENT_MODE
endif
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT
ARCH := arm
ifeq ($(CROSS_COMPILE),)
       CROSS_COMPILE = arm-hisiv200-linux-
endif
MODULE_NAME := rtl8192eu
ifeq ($(KSRC),)
       KSRC := ../../../../../../kernel/linux-3.4.y
endif
endif

ifeq ($(CONFIG_PLATFORM_HISILICON_HI3798), y)
ccflags-y += -DCONFIG_PLATFORM_HISILICON
ccflags-y += -DCONFIG_PLATFORM_HISILICON_HI3798
#ccflags-y += -DCONFIG_PLATFORM_HISILICON_HI3798_MV200_HDMI_DONGLE
ccflags-y += -DCONFIG_LITTLE_ENDIAN
# default setting for Android
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DCONFIG_IOCTL_CFG80211
ccflags-y += -DRTW_USE_CFG80211_STA_EVENT
# default setting for Android 5.x and later
#ccflags-y += -DCONFIG_RADIO_WORK

# If system could power on and recognize Wi-Fi SDIO automatically,
# platfrom operations are not necessary.
#ifeq ($(CONFIG_SDIO_HCI), y)
#ccflags-y += -DCONFIG_PLATFORM_OPS
#_PLATFORM_FILES += platform/platform_hisilicon_hi3798_sdio.o
#ccflags-y += -DCONFIG_HISI_SDIO_ID=1
#endif

ARCH ?= arm
CROSS_COMPILE ?= /HiSTBAndroidV600R003C00SPC021_git_0512/device/hisilicon/bigfish/sdk/tools/linux/toolchains/arm-histbv310-linux/bin/arm-histbv310-linux-
ifndef KSRC
KSRC := /HiSTBAndroidV600R003C00SPC021_git_0512/device/hisilicon/bigfish/sdk/source/kernel/linux-3.18.y
KSRC += O=/HiSTBAndroidV600R003C00SPC021_git_0512/out/target/product/Hi3798MV200/obj/KERNEL_OBJ
endif

ifeq ($(CONFIG_RTL8822B), y)
ifeq ($(CONFIG_SDIO_HCI), y)
CONFIG_RTL8822BS ?= m
USER_MODULE_NAME := rtl8822bs
endif
endif

endif

# Platform setting
ifeq ($(CONFIG_PLATFORM_ARM_SPREADTRUM_6820), y)
ifeq ($(CONFIG_ANDROID_2X), y)
ccflags-y += -DANDROID_2X
endif
ccflags-y += -DCONFIG_PLATFORM_SPRD
ccflags-y += -DPLATFORM_SPREADTRUM_6820
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ifeq ($(RTL871X), rtl8188e)
ccflags-y += -DSOFTAP_PS_DURATION=50
endif
ifeq ($(CONFIG_SDIO_HCI), y)
ccflags-y += -DCONFIG_PLATFORM_OPS
_PLATFORM_FILES += platform/platform_sprd_sdio.o
endif
endif

ifeq ($(CONFIG_PLATFORM_ARM_SPREADTRUM_8810), y)
ifeq ($(CONFIG_ANDROID_2X), y)
ccflags-y += -DANDROID_2X
endif
ccflags-y += -DCONFIG_PLATFORM_SPRD
ccflags-y += -DPLATFORM_SPREADTRUM_8810
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ifeq ($(RTL871X), rtl8188e)
ccflags-y += -DSOFTAP_PS_DURATION=50
endif
ifeq ($(CONFIG_SDIO_HCI), y)
ccflags-y += -DCONFIG_PLATFORM_OPS
_PLATFORM_FILES += platform/platform_sprd_sdio.o
endif
endif

ifeq ($(CONFIG_PLATFORM_ARM_WMT), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT
ccflags-y += -DCONFIG_PLATFORM_OPS
ifeq ($(CONFIG_SDIO_HCI), y)
_PLATFORM_FILES += platform/platform_ARM_WMT_sdio.o
endif
ARCH := arm
CROSS_COMPILE := /home/android_sdk/WonderMedia/wm8880-android4.4/toolchain/arm_201103_gcc4.5.2/mybin/arm_1103_le-
KSRC := /home/android_sdk/WonderMedia/wm8880-android4.4/kernel4.4/
MODULE_NAME :=8189es_kk
endif

ifeq ($(CONFIG_PLATFORM_RTK119X), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
#ccflags-y += -DCONFIG_PLATFORM_ARM_SUN7I
ccflags-y += -DCONFIG_TRAFFIC_PROTECT
# default setting for Android 4.1, 4.2
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT
#ccflags-y +=  -DCONFIG_QOS_OPTIMIZATION
ccflags-y += -DCONFIG_QOS_OPTIMIZATION

#ccflags-y += -DCONFIG_#PLATFORM_OPS
ifeq ($(CONFIG_USB_HCI), y)
ccflags-y += -DCONFIG_USE_USB_BUFFER_ALLOC_TX
#_PLATFORM_FILES += platform/platform_ARM_SUNxI_usb.o
endif
ifeq ($(CONFIG_SDIO_HCI), y)
_PLATFORM_FILES += platform/platform_ARM_SUNnI_sdio.o
endif

ARCH := arm

# ==== Cross compile setting for Android 4.4 SDK =====
#CROSS_COMPILE := arm-linux-gnueabihf-
KVER  := 3.10.24
#KSRC :=/home/android_sdk/Allwinner/a20/android-kitkat44/lichee/linux-3.4
CROSS_COMPILE := /home/realtek/software_phoenix/phoenix/toolchain/usr/local/arm-2013.11/bin/arm-linux-gnueabihf-
KSRC := /home/realtek/software_phoenix/linux-kernel
MODULE_NAME := 8192eu

endif

# Actions-Micro use this flag for DHC 1195 and DHC 1395
ifeq ($(CONFIG_PLATFORM_RTK119X_AM), y)
ccflags-y += -DCONFIG_PLATFORM_RTK119X_AM
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DCONFIG_FULL_CH_IN_P2P_HANDSHAKE
ccflags-y += -DCONFIG_SEL_P2P_IFACE=2
ccflags-y += -DCONFIG_IFACE_NUMBER=3
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT

ifeq ($(CONFIG_USB_HCI), y)
ccflags-y += -DCONFIG_USE_USB_BUFFER_ALLOC_TX
endif

ARCH := arm

#CROSS_COMPILE := arm-linux-gnueabihf-
KVER  := 3.10.24
#KSRC :=
CROSS_COMPILE :=
endif

ifeq ($(CONFIG_PLATFORM_RTK129X), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ccflags-y += -DCONFIG_PLATFORM_RTK129X
ccflags-y += -DCONFIG_TRAFFIC_PROTECT
# default setting for Android 4.1, 4.2
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT
#ccflags-y += -DCONFIG_P2P_IPS -DCONFIG_QOS_OPTIMIZATION
ccflags-y += -DCONFIG_QOS_OPTIMIZATION
# Enable this for Android 5.0
ccflags-y += -DCONFIG_RADIO_WORK
ifeq ($(CONFIG_RTL8821C)$(CONFIG_SDIO_HCI),yy)
ccflags-y += -DCONFIG_WAKEUP_GPIO_INPUT_MODE
ccflags-y += -DCONFIG_BT_WAKE_HST_OPEN_DRAIN
endif
ccflags-y += -Wno-error=date-time
# default setting for Android 7.0
ifeq ($(RTK_ANDROID_VERSION), nougat)
ccflags-y += -DRTW_P2P_GROUP_INTERFACE=1
endif
#ccflags-y += -DCONFIG_#PLATFORM_OPS
ifeq ($(CONFIG_USB_HCI), y)
ccflags-y += -DCONFIG_USE_USB_BUFFER_ALLOC_TX
endif

ARCH := arm64

# ==== Cross compile setting for Android 4.4 SDK =====
#CROSS_COMPILE := arm-linux-gnueabihf-
#KVER  := 4.1.10
#CROSS_COMPILE := $(CROSS)
#KSRC := $(LINUX_KERNEL_PATH)
CROSS_COMPILE := /home/android_sdk/DHC/trunk-6.0.0_r1-QA160627/phoenix/toolchain/asdk64-4.9.4-a53-EL-3.10-g2.19-a64nt-160307/bin/asdk64-linux-
KSRC := /home/android_sdk/DHC/trunk-6.0.0_r1-QA160627/linux-kernel
endif

ifeq ($(CONFIG_PLATFORM_RTK1319), y)
ccflags-y += -DCONFIG_PLATFORM_RTK1319
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ccflags-y += -DCONFIG_TRAFFIC_PROTECT
# default setting for Android 4.1, 4.2
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT
#ccflags-y += -DCONFIG_P2P_IPS -DCONFIG_QOS_OPTIMIZATION
ccflags-y += -DCONFIG_QOS_OPTIMIZATION
# Enable this for Android 5.0
ccflags-y += -DCONFIG_RADIO_WORK
ifeq ($(CONFIG_RTL8821C)$(CONFIG_SDIO_HCI),yy)
ccflags-y += -DCONFIG_WAKEUP_GPIO_INPUT_MODE
ccflags-y += -DCONFIG_BT_WAKE_HST_OPEN_DRAIN
endif
ccflags-y += -Wno-error=date-time
# default setting for Android 7.0
ifeq ($(RTK_ANDROID_VERSION), nougat)
ccflags-y += -DRTW_P2P_GROUP_INTERFACE=1
endif
#ccflags-y += -DCONFIG_#PLATFORM_OPS
ifeq ($(CONFIG_USB_HCI), y)
ccflags-y += -DCONFIG_USE_USB_BUFFER_ALLOC_TX
endif

ARCH := arm64

# ==== Cross compile setting for Android 4.4 SDK =====
#CROSS_COMPILE := arm-linux-gnueabihf-
#KVER  := 4.1.10
#CROSS_COMPILE := $(CROSS)
#KSRC := $(LINUX_KERNEL_PATH)
CROSS_COMPILE := /home/android_sdk/DHC/trunk-6.0.0_r1-QA160627/phoenix/toolchain/asdk64-4.9.4-a53-EL-3.10-g2.19-a64nt-160307/bin/asdk64-linux-
KSRC := /home/android_sdk/DHC/trunk-6.0.0_r1-QA160627/linux-kernel
endif

ifeq ($(CONFIG_PLATFORM_RTK390X), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ccflags-y += -DCONFIG_PLATFORM_RTK390X
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT
ccflags-y += -DCONFIG_RTW_NETIF_SG
ifeq ($(CONFIG_USB_HCI), y)
ccflags-y += -DCONFIG_USE_USB_BUFFER_ALLOC_TX
endif

ARCH:=rlx

CROSS_COMPILE:=mips-linux-
KSRC:= /home/realtek/share/Develop/IPCAM_SDK/RealSil/rts3901_sdk_v1.2_vanilla/linux-3.10

endif

ifeq ($(CONFIG_PLATFORM_NOVATEK_NT72668), y)
ccflags-y += -DCONFIG_PLATFORM_NOVATEK_NT72668
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT
ccflags-y += -DCONFIG_USE_USB_BUFFER_ALLOC_RX
ccflags-y += -DCONFIG_USE_USB_BUFFER_ALLOC_TX
ARCH ?= arm
CROSS_COMPILE := arm-linux-gnueabihf-
KVER := 3.8.0
KSRC := /Custom/Novatek/TCL/linux-3.8_header
#KSRC := $(KERNELDIR)
endif

ifeq ($(CONFIG_PLATFORM_ARM_TCC8930_JB42), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
# default setting for Android 4.1, 4.2
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT
ARCH := arm
CROSS_COMPILE := /home/android_sdk/Telechips/v13.05_r1-tcc-android-4.2.2_tcc893x-evm_build/prebuilts/gcc/linux-x86/arm/arm-eabi-4.6/bin/arm-eabi-
KSRC := /home/android_sdk/Telechips/v13.05_r1-tcc-android-4.2.2_tcc893x-evm_build/kernel
MODULE_NAME := wlan
endif 

ifeq ($(CONFIG_PLATFORM_RTL8197D), y)
ccflags-y += -DCONFIG_BIG_ENDIAN -DCONFIG_PLATFORM_RTL8197D
export DIR_LINUX=$(shell pwd)/../SDK/rlxlinux-sdk321-v50/linux-2.6.30
ARCH ?= rlx
CROSS_COMPILE:= $(DIR_LINUX)/../toolchain/rsdk-1.5.5-5281-EB-2.6.30-0.9.30.3-110714/bin/rsdk-linux-
KSRC := $(DIR_LINUX)
endif

ifeq ($(CONFIG_PLATFORM_AML_S905), y)
ccflags-y += -DCONFIG_PLATFORM_AML_S905
ccflags-y += -DCONFIG_LITTLE_ENDIAN -fno-pic
# default setting for Android
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DCONFIG_IOCTL_CFG80211
ccflags-y += -DRTW_USE_CFG80211_STA_EVENT
# default setting for Android 5.x and later
ccflags-y += -DCONFIG_RADIO_WORK

ifeq ($(CONFIG_SDIO_HCI), y)
ccflags-y += -DCONFIG_PLATFORM_OPS
_PLATFORM_FILES += platform/platform_aml_s905_sdio.o
endif

ARCH ?= arm64
CROSS_COMPILE ?= /4.4_S905L_8822bs_compile/gcc-linaro-aarch64-linux-gnu-4.9-2014.09_linux/bin/aarch64-linux-gnu-
ifndef KSRC
KSRC := /4.4_S905L_8822bs_compile/common
# To locate output files in a separate directory.
KSRC += O=/4.4_S905L_8822bs_compile/KERNEL_OBJ
endif

ifeq ($(CONFIG_RTL8822B), y)
ifeq ($(CONFIG_SDIO_HCI), y)
CONFIG_RTL8822BS ?= m
USER_MODULE_NAME := 8822bs
endif
endif

endif

ifeq ($(CONFIG_PLATFORM_ZTE_ZX296716), y)
ccflags-y += -Wno-error=date-time
ccflags-y += -DCONFIG_PLATFORM_ZTE_ZX296716
ccflags-y += -DCONFIG_LITTLE_ENDIAN
# default setting for Android
ccflags-y += -DCONFIG_CONCURRENT_MODE
ccflags-y += -DCONFIG_IOCTL_CFG80211
ccflags-y += -DRTW_USE_CFG80211_STA_EVENT
# default setting for Android 5.x and later
#ccflags-y += -DCONFIG_RADIO_WORK

ifeq ($(CONFIG_SDIO_HCI), y)
# mark this temporarily
#ccflags-y += -DCONFIG_PLATFORM_OPS
#_PLATFORM_FILES += platform/platform_zte_zx296716_sdio.o
endif

ARCH ?= arm64
CROSS_COMPILE ?=
KSRC ?=

ifeq ($(CONFIG_RTL8822B), y)
ifeq ($(CONFIG_SDIO_HCI), y)
CONFIG_RTL8822BS ?= m
USER_MODULE_NAME := 8822bs
endif
endif

endif

ifeq ($(CONFIG_PLATFORM_RISCV_LIPI4A), y)
ccflags-y += -DCONFIG_LITTLE_ENDIAN
ccflags-y += -DCONFIG_IOCTL_CFG80211 -DRTW_USE_CFG80211_STA_EVENT
ccflags-y += -march=rv64ima_zicsr_zifencei
ARCH ?= riscv
CROSS_COMPILE ?=
KVER  := $(shell uname -r)
KSRC := /lib/modules/$(KVER)/build
MODDESTDIR := /lib/modules/$(KVER)/kernel/drivers/net/wireless/
INSTALL_PREFIX :=
STAGINGMODDIR := /lib/modules/$(KVER)/kernel/drivers/staging

endif

########### CUSTOMER ################################
ifeq ($(CONFIG_CUSTOMER_HUAWEI_GENERAL), y)
CONFIG_CUSTOMER_HUAWEI = y
endif

ifeq ($(CONFIG_CUSTOMER_HUAWEI), y)
ccflags-y += -DCONFIG_HUAWEI_PROC
endif

CONFIG_PLATFORM_CMAP_INTFS = n
ifeq ($(CONFIG_PLATFORM_CMAP_INTFS), y)
PLATFORM_CMAP_INTFS_TYPE = 00
ccflags-y += -DCONFIG_PLATFORM_CMAP_INTFS -DCMAP_UNASSOC_METRICS_STA_MAX=32
_OS_INTFS_FILES += os_dep/linux/custom_multiap_intfs/custom_multiap_intfs.o
_PLATFORM_FILES += platform/custom_multiap_intfs_$(PLATFORM_CMAP_INTFS_TYPE).o
endif

ifeq ($(CONFIG_MULTIDRV), y)

ifeq ($(CONFIG_SDIO_HCI), y)
MODULE_NAME := rtw_sdio
endif

ifeq ($(CONFIG_USB_HCI), y)
MODULE_NAME := rtw_usb
endif

ifeq ($(CONFIG_PCI_HCI), y)
MODULE_NAME := rtw_pci
endif


endif

USER_MODULE_NAME ?=
ifneq ($(USER_MODULE_NAME),)
MODULE_NAME := $(USER_MODULE_NAME)
endif

ifneq ($(KERNELRELEASE),)

########### this part for *.mk ############################
include $(src)/hal/phydm/phydm.mk

########### HAL_RTL8822B #################################
ifeq ($(CONFIG_RTL8822B), y)
# Chip cfgs for Rust `#[cfg(CONFIG_RTL8822B)]` (see rust/hal_dm_phydm_iqk_lck.inc.rs).
rustflags-y += --cfg CONFIG_RTL8822B
include $(src)/rtl8822b.mk
endif

########### HAL_RTL8821C #################################
ifeq ($(CONFIG_RTL8821C), y)
rustflags-y += --cfg CONFIG_RTL8821C
include $(src)/rtl8821c.mk
endif

########### HAL_RTL8822C #################################
ifeq ($(CONFIG_RTL8822C), y)
rustflags-y += --cfg CONFIG_RTL8822C
include $(src)/rtl8822c.mk
endif

########### HAL_RTL8814B #################################
ifeq ($(CONFIG_RTL8814B), y)
rustflags-y += --cfg CONFIG_RTL8814B
include $(src)/rtl8814b.mk
endif

########### HAL_RTL8723F #################################
ifeq ($(CONFIG_RTL8723F), y)
rustflags-y += --cfg CONFIG_RTL8723F
include $(src)/rtl8723f.mk
endif

rtk_core :=	core/rtw_cmd.o \
		core/rtw_cmd_queue.o \
		core/rtw_cmd_priv.o \
		core/rtw_cmd_thread.o \
		core/rtw_debug.o \
		core/rtw_debug_rest.o \
		core/rtw_io.o \
		core/rtw_io_rest.o \
		core/rtw_ioctl_query.o \
		core/rtw_ioctl_set.o \
		core/rtw_ieee80211.o \
		core/rtw_ieee80211_rest.o \
		core/rtw_mlme.o \
		core/rtw_mlme_rest.o \
		core/rtw_mlme_ext.o \
		core/rtw_mlme_ext_rest.o \
		core/rtw_mi.o \
		core/rtw_mi_status.o \
		core/rtw_mi_status_aux.o \
		core/rtw_mi_status_check.o \
		core/rtw_wlan_util.o \
		core/rtw_vht.o \
		core/rtw_vht_build.o \
		core/rtw_vht_build_rust_acc.o \
		core/rtw_vht_rest.o \
		core/rtw_pwrctrl.o \
		core/rtw_rf.o \
		core/rtw_rf_op_class_pref.o \
		core/rtw_rf_op_class_dump.o \
		core/rtw_rf_dump_txpwr_lmt.o \
		core/rtw_rf_kfree_tx_gain.o \
		core/rtw_rf_rest.o \
		core/rtw_chplan_rest.o \
		core/monitor/rtw_radiotap.o \
		core/rtw_recv.o \
		core/rtw_recv_rest.o \
		core/rtw_recv_llc_rest.o \
		core/rtw_recv_signal_rest.o \
		core/rtw_recv_pn_rest.o \
		core/rtw_recv_sta_rest.o \
		core/rtw_recv_sta_rust_acc.o \
		core/rtw_recv_bh_dbg_shim.o \
		core/rtw_recv_ap_ps_shim.o \
		core/rtw_sta_mgt.o \
		core/rtw_sta_mgt_rest.o \
		core/rtw_sta_mgt_stctl.o \
		core/rtw_sta_mgt_lookup.o \
		core/rtw_sta_mgt_alloc.o \
		core/rtw_sta_mgt_free.o \
		core/rtw_ap.o \
		core/rtw_ap_rest.o \
		core/rtw_ap_sta_ie.o \
		core/rtw_ap_sta_ie_rates.o \
		core/rtw_ap_sta_ie_wmm_ht.o \
		core/rtw_ap_sta_ie_vht_multiap.o \
		core/rtw_ap_sta_ie_sec.o \
		core/rtw_ap_bcn_ie.o \
		core/rtw_ap_bcn_ie_rust_acc.o \
		core/rtw_ap_bcn_update.o \
		core/rtw_ap_bcn_update_rust_acc.o \
		core/rtw_ap_bcn_dispatch_rust_acc.o \
		core/rtw_ap_bmc_update.o \
		core/rtw_ap_bmc_update_rust_acc.o \
		core/rtw_ap_sta_alive.o \
		core/rtw_ap_sta_alive_rust_acc.o \
		core/rtw_ap_expire_auth.o \
		core/rtw_ap_expire_auth_rust_acc.o \
		core/rtw_ap_expire_preflight.o \
		core/rtw_ap_aka_chk.o \
		core/rtw_ap_aka_chk_rust_acc.o \
		core/rtw_ap_rf18_restore.o \
		core/rtw_ap_rf18_restore_rust_acc.o \
		core/rtw_ap_sta_ra.o \
		core/rtw_ap_sta_ra_rust_acc.o \
		core/rtw_ap_sta_info.o \
		core/rtw_ap_sta_info_rust_acc.o \
		core/rtw_ap_sta_info_apmode.o \
		core/rtw_ap_sta_info_apmode_rust_acc.o \
		core/rtw_ap_expire_asoc.o \
		core/rtw_ap_expire_asoc_rust_acc.o \
		core/rtw_ap_expire_asoc_list.o \
		core/rtw_ap_expire_chk_alive.o \
		core/rtw_ap_expire_timeout.o \
		core/rtw_ap_expire_timeout_rust_acc.o \
		core/rtw_ap_sta_ie_rust_acc.o \
		core/wds/rtw_wds.o \
		core/mesh/rtw_mesh.o \
		core/mesh/rtw_mesh_pathtbl.o \
		core/mesh/rtw_mesh_hwmp.o \
		core/rtw_xmit.o	\
		core/rtw_xmit_rest.o \
		core/rtw_xmit_qos_rest.o \
		core/rtw_xmit_sctx_rest.o \
		core/rtw_xmit_update_attrib_rest.o \
		core/rtw_xmit_update_attrib_main_rest.o \
		core/rtw_xmit_update_attrib_sec_rest.o \
		core/rtw_p2p.o \
		core/rtw_rson.o \
		core/rtw_tdls.o \
		core/rtw_br_ext.o \
		core/rtw_iol.o \
		core/rtw_iol_rest.o \
		core/rtw_sreset.o \
		core/rtw_btcoex_wifionly.o \
		core/rtw_btcoex.o \
		core/rtw_beamforming.o \
		core/rtw_beamforming_cmd_rust_shim.o \
		core/rtw_beamforming_rust_shim.o \
		core/rtw_beamforming_txvector_cap_rust_shim.o \
		core/rtw_beamforming_sound_rust_shim.o \
		core/rtw_odm.o \
		core/rtw_odm_phydm_init.o \
		core/rtw_odm_adaptivity_leaf.o \
		core/rtw_odm_radar_txpwr_leaf.o \
		core/rtw_rm.o \
		core/rtw_rm_fsm.o \
		core/rtw_ft.o \
		core/rtw_wnm.o \
		core/rtw_mbo.o \
		core/rtw_rm_util.o \
		core/rtw_rm_util_rest.o \
		core/efuse/rtw_efuse.o \
		core/rtw_roch.o

ifeq ($(CONFIG_SDIO_HCI), y)
rtk_core += core/rtw_sdio.o
endif

ifeq ($(CONFIG_RUST),)
rtk_core += core/rtw_security.o
else
rtk_core += core/rtw_security_rest.o
endif

ccflags-y += -I$(src)/core/crypto
ifeq ($(CONFIG_RUST),)
rtk_core += \
		core/crypto/aes-internal.o \
		core/crypto/aes-internal-enc.o
endif
ifeq ($(CONFIG_RUST),)
rtk_core += \
		core/rtw_swcrypto.o
endif
rtk_core += \
		core/rtw_swcrypto_rest.o

ifeq ($(CONFIG_RUST),)
rtk_core += \
		core/rtw_chplan.o
endif

ifeq ($(CONFIG_RUST),)
rtk_core += core/crypto/ccmp.o
endif

# W2-07/W2-08: full aes-gcm unit in rust/aes_gcm.rs when CONFIG_RUST.
ifeq ($(CONFIG_RUST),)
rtk_core += core/crypto/aes-gcm.o
endif

$(MODULE_NAME)-y += $(rtk_core)

$(MODULE_NAME)-$(CONFIG_WAPI_SUPPORT) += core/rtw_wapi.o	\
					core/rtw_wapi_sms4_rest.o
ifeq ($(CONFIG_RUST),)
$(MODULE_NAME)-$(CONFIG_WAPI_SUPPORT) += core/rtw_wapi_sms4.o
endif

$(MODULE_NAME)-y += $(_OS_INTFS_FILES)
$(MODULE_NAME)-y += $(_HAL_INTFS_FILES)
$(MODULE_NAME)-y += $(_PHYDM_FILES)
$(MODULE_NAME)-y += $(_BTC_FILES)
$(MODULE_NAME)-y += $(_PLATFORM_FILES)

$(MODULE_NAME)-$(CONFIG_MP_INCLUDED) += core/rtw_mp.o

ifeq ($(CONFIG_RTL8723B), y)
$(MODULE_NAME)-$(CONFIG_MP_INCLUDED)+= core/rtw_bt_mp.o
endif

# Rust-for-Linux: link .rs objects only when the target kernel has CONFIG_RUST=y.
# C-only builds (distro headers without Rust) omit migrated crypto TUs — no
# ifndef CONFIG_RUST fallback; use a Rust-enabled KDIR for migration work.
ifdef CONFIG_RUST
$(MODULE_NAME)-y += rust/kbuild_stub.o
$(MODULE_NAME)-y += rust/scaffold.o
$(MODULE_NAME)-y += rust/ffi.o
$(MODULE_NAME)-y += rust/domain_types.o
$(MODULE_NAME)-y += rust/aes_ctr.o
$(MODULE_NAME)-y += rust/aes_omac1.o
$(MODULE_NAME)-y += rust/gcmp.o
$(MODULE_NAME)-y += rust/aes_siv.o
$(MODULE_NAME)-y += rust/aes_ccm.o
$(MODULE_NAME)-y += rust/aes_gcm.o
$(MODULE_NAME)-y += rust/ccmp.o
$(MODULE_NAME)-y += rust/aes_internal.o
$(MODULE_NAME)-y += rust/aes_internal_enc.o
$(MODULE_NAME)-y += rust/sha256.o
$(MODULE_NAME)-y += rust/sha256_prf.o
# rtw_registrypriv_amsdu_mode uses AMSDU_MODE_OFFSET in rust/rtw_crypto_wrap.rs —
# re-run L1 after any include/drv_types.h _adapter layout change.
$(MODULE_NAME)-y += rust/rtw_crypto_wrap.o
# rtw_regsty_is_excl_chs uses EXCL_CHS_OFFSET in rust/rtw_chplan.rs — re-run L1
# after any registry_priv layout change.
# RUSTFLAGS_<stem>.o is not applied to out-of-tree rustc; rustflags-y is.
ifeq ($(CONFIG_TXPWR_LIMIT), y)
rustflags-y += --cfg txpwr_limit
ccflags-y += -DCONFIG_RUST_TXPWR_LMT
rustflags-y += --cfg rust_txpwr_lmt
endif
ifneq ($(_autoconf_has_multi_ap),)
ccflags-y += -DCONFIG_RUST_MLME_UNASSOC
rustflags-y += --cfg rust_mlme_unassoc --cfg config_rtw_multi_ap
endif
ifneq ($(filter -DCONFIG_RTW_MULTI_AP,$(USER_EXTRA_CFLAGS)),)
ccflags-y += -DCONFIG_RUST_MLME_UNASSOC
rustflags-y += --cfg rust_mlme_unassoc --cfg config_rtw_multi_ap
endif
ifeq ($(CONFIG_LAYER2_ROAMING), y)
ccflags-y += -DCONFIG_RUST_MLME_ROAMING
rustflags-y += --cfg rust_mlme_roaming
endif
ccflags-y += -DCONFIG_RUST_MLME_WMM_RSN
rustflags-y += --cfg rust_mlme_wmm_rsn
# W3-219: align Rust wmmps proc cfg with C — derive only from autoconf.h probe (same as ~2909).
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_WMMPS_STA' $(src)/include/autoconf.h 2>/dev/null && echo y),)
ccflags-y += -DCONFIG_WMMPS_STA
endif
ccflags-y += -DCONFIG_RUST_MLME_EXT_REST
ccflags-y += -DCONFIG_RUST_MLME_EXT_MGNT_ATTRIB
ccflags-y += -DCONFIG_RUST_MLME_EXT_PEER_ALIVE
ccflags-y += -DCONFIG_RUST_MLME_EXT_SCAN
ccflags-y += -DCONFIG_RUST_MLME_EXT_SCAN_CH
ccflags-y += -DCONFIG_RUST_MLME_EXT_PICK_CH
ccflags-y += -DCONFIG_RUST_MLME_EXT_SITESURVEY_CMD
ccflags-y += -DCONFIG_RUST_MLME_EXT_BAND_IE
ccflags-y += -DCONFIG_RUST_MLME_HT_RESTRUCTURE
ccflags-y += -DCONFIG_80211D
ccflags-y += -DCONFIG_RUST_MLME_80211D
ccflags-y += -DCONFIG_RUST_STA_MGT_STCTL
ccflags-y += -DCONFIG_RUST_STA_MGT_LOOKUP
ccflags-y += -DCONFIG_RUST_STA_MGT_ALLOC
ccflags-y += -DCONFIG_RUST_STA_MGT_FREE
ccflags-y += -DCONFIG_RUST_STA_MGT_FREE_INIT
ccflags-y += -DCONFIG_RUST_STA_MGT_FREE_STAINFO
ccflags-y += -DCONFIG_RUST_STA_MGT_FREE_DEINIT
ccflags-y += -DCONFIG_RUST_STA_MGT_FREE_BCMc
ccflags-y += -DCONFIG_RUST_AP_STA_IE
ccflags-y += -DCONFIG_RUST_AP_STA_IE_SEC
ccflags-y += -DCONFIG_RUST_AP_STA_ALIVE
ccflags-y += -DCONFIG_RUST_AP_STA_RA
ccflags-y += -DCONFIG_RUST_AP_STA_INFO
ccflags-y += -DCONFIG_RUST_AP_STA_INFO_APMODE
ccflags-y += -DCONFIG_RUST_AP_EXPIRE_ASOC
ccflags-y += -DCONFIG_RUST_AP_EXPIRE_AUTH
ccflags-y += -DCONFIG_RUST_AP_AKA_CHK
ccflags-y += -DCONFIG_RUST_AP_RF18_RESTORE
ccflags-y += -DCONFIG_RUST_AP_EXPIRE_TIMEOUT
ccflags-y += -DCONFIG_RUST_AP_REST
ccflags-y += -DCONFIG_RUST_AP_BCN_IE
ccflags-y += -DCONFIG_RUST_AP_BMC_UPDATE
ccflags-y += -DCONFIG_RUST_VHT_BUILD
ccflags-y += -DCONFIG_RUST_AP_BCN_UPDATE
ccflags-y += -DCONFIG_RUST_AP_BCN_DISPATCH
ccflags-y += -DCONFIG_RUST_RF_OP_CLASS_PREF
ccflags-y += -DCONFIG_RUST_RF_OP_CLASS_DUMP
ccflags-y += -DCONFIG_RUST_RF_DUMP_TXPWR_LMT
ccflags-y += -DCONFIG_RUST_RF_KFREE_TX_GAIN
ccflags-y += -DCONFIG_RUST_RF_KFREE_TX_GAIN_SET
ccflags-y += -DCONFIG_RUST_ODM_PHYDM_INIT
ccflags-y += -DCONFIG_RUST_ODM_ADAPTIVITY_LEAF
ccflags-y += -DCONFIG_RUST_CMD_PRIV
ccflags-y += -DCONFIG_RUST_CMD_PRIV_EVT
ccflags-y += -DCONFIG_RUST_CMD_QUEUE
ccflags-y += -DCONFIG_RUST_CMD_THREAD
ccflags-y += -DCONFIG_RUST_CMD_THREAD_LOOP
ccflags-y += -DCONFIG_RUST_RECV_STA
ccflags-y += -DCONFIG_RUST_RECV_SIGNAL
ccflags-y += -DCONFIG_RUST_RTW_DEBUG
# W3-152/W3-153 proc helpers. Gate them on the make variables above.
# Forcing -DCONFIG_WOWLAN here used to override CONFIG_WOWLAN=n, enable
# suspend WoWLAN (rtw_wow_enable defaults to 1), and shift registrypriv
# so rtw_registrypriv_amsdu_mode read the wrong byte.
rustflags-y += --cfg config_rust_rtw_debug_test_hooks
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_EVENT_THREAD_MODE' $(src)/include/autoconf.h 2>/dev/null && echo y),)
rustflags-y += --cfg event_thread_mode
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_FW_C2H_REG' $(src)/include/autoconf.h 2>/dev/null && echo y),)
rustflags-y += --cfg c2h_wk
endif
rustflags-y += --cfg rust_mlme_ext_rest
rustflags-y += --cfg rust_mlme_ext_mgnt_attrib
rustflags-y += --cfg rust_mlme_ext_peer_alive
rustflags-y += --cfg rust_mlme_ext_scan --cfg rust_mlme_ext_scan_ch
rustflags-y += --cfg rust_mlme_ext_pick_ch
rustflags-y += --cfg rust_mlme_ext_sitesurvey_cmd
rustflags-y += --cfg rust_mlme_ext_band_ie
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_RTW_MESH' $(src)/include/autoconf.h 2>/dev/null && echo y),)
rustflags-y += --cfg config_rtw_mesh
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_RTW_TOKEN_BASED_XMIT' $(src)/include/autoconf.h 2>/dev/null && echo y),)
rustflags-y += --cfg config_rtw_token_based_xmit
endif
# Match C #ifdef CONFIG_RTW_ACS (autoconf.h, drv_conf.h via 80211k/hostapd, or -D on ccflags).
_rust_cfg_rtw_acs :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_RTW_ACS' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_rtw_acs := y
endif
ifneq ($(filter -DCONFIG_RTW_ACS,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_rtw_acs := y
endif
ifneq ($(filter -DCONFIG_RTW_HOSTAPD_ACS,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_rtw_acs := y
endif
ifeq ($(CONFIG_RTW_80211K), y)
_rust_cfg_rtw_acs := y
endif
ifeq ($(shell test $(CONFIG_RTW_ANDROID) -ge 10 2>/dev/null; echo $$?), 0)
_rust_cfg_rtw_acs := y
endif
ifneq ($(_rust_cfg_rtw_acs),)
rustflags-y += --cfg config_rtw_acs
endif
_rust_cfg_rtw_acs_dbg :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_RTW_ACS_DBG' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_rtw_acs_dbg := y
endif
ifneq ($(filter -DCONFIG_RTW_ACS_DBG,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_rtw_acs_dbg := y
endif
ifneq ($(_rust_cfg_rtw_acs_dbg),)
rustflags-y += --cfg config_rtw_acs_dbg
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_DETECT_CPWM_BY_POLLING' $(src)/include/autoconf.h 2>/dev/null && echo y),)
endif
ifneq ($(filter -DCONFIG_CONCURRENT_MODE,$(ccflags-y)),)
rustflags-y += --cfg config_concurrent_mode
endif
ifneq ($(filter -DCONFIG_IOCTL_CFG80211,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
endif
# Match drv_conf.h: CONFIG_MI_WITH_MBSSID_CAM when IFACE_NUMBER > 2 and not GEN3.
_config_iface_gt2 := $(filter -DCONFIG_IFACE_NUMBER=3 -DCONFIG_IFACE_NUMBER=4 -DCONFIG_IFACE_NUMBER=5 -DCONFIG_IFACE_NUMBER=6 -DCONFIG_IFACE_NUMBER=7 -DCONFIG_IFACE_NUMBER=8,$(ccflags-y) $(USER_EXTRA_CFLAGS))
_rust_cfg_mi_with_mbssid_cam :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_MI_WITH_MBSSID_CAM' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_mi_with_mbssid_cam := y
endif
ifneq ($(filter -DCONFIG_MI_WITH_MBSSID_CAM,$(ccflags-y) $(USER_EXTRA_CFLAGS)),)
_rust_cfg_mi_with_mbssid_cam := y
endif
ifneq ($(_config_iface_gt2),)
_rust_cfg_mi_with_mbssid_cam_from_iface := y
ifeq ($(CONFIG_RTL8814B), y)
_rust_cfg_mi_with_mbssid_cam_from_iface :=
endif
ifneq ($(filter -DCONFIG_HWMPCAP_GEN3 -DCONFIG_RTL8814B,$(ccflags-y) $(USER_EXTRA_CFLAGS)),)
_rust_cfg_mi_with_mbssid_cam_from_iface :=
endif
ifneq ($(_rust_cfg_mi_with_mbssid_cam_from_iface),)
_rust_cfg_mi_with_mbssid_cam := y
endif
endif
ifneq ($(_rust_cfg_mi_with_mbssid_cam),)
rustflags-y += --cfg config_mi_with_mbssid_cam
endif
_rust_cfg_mbssid_cam :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_MBSSID_CAM' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_mbssid_cam := y
endif
ifneq ($(filter -DCONFIG_MBSSID_CAM,$(ccflags-y) $(USER_EXTRA_CFLAGS)),)
_rust_cfg_mbssid_cam := y
endif
# Mirror drv_conf.h: CONFIG_MBSSID_CAM when IFACE_NUMBER>2 enables MI_WITH_MBSSID_CAM.
ifneq ($(_rust_cfg_mi_with_mbssid_cam_from_iface),)
_rust_cfg_mbssid_cam := y
endif
ifneq ($(_rust_cfg_mbssid_cam),)
rustflags-y += --cfg config_mbssid_cam
endif
HAL_COM_L1_MBID_CAM_REF := $(if $(_rust_cfg_mbssid_cam),tests/host/hal/hal_com_mbid_cam_l1_ref.o,)
_rust_cfg_tsf_reset_offload :=
ifneq ($(filter -DCONFIG_TSF_RESET_OFFLOAD,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_tsf_reset_offload := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_TSF_RESET_OFFLOAD\b' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_tsf_reset_offload := y
endif
ifneq ($(_rust_cfg_tsf_reset_offload),)
rustflags-y += --cfg config_tsf_reset_offload
endif
rustflags-y += --cfg rust_mlme_ht_restructure
rustflags-y += --cfg rust_mlme_80211d
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_BEAMFORMING' $(src)/include/autoconf.h 2>/dev/null && echo y),)
ifeq ($(CONFIG_RTL8822B), y)
ifneq ($(W3_197_LEGACY_L1), 1)
rustflags-y += --cfg beamforming_version_2
rustflags-y += --cfg w3_201_txvector_kernel
endif
endif
endif
# W3-187: kernel rtw_set_ps_mode Rust cfgs (mirror host L2 SET_PS_RUSTCFGS + autoconf).
ifeq ($(CONFIG_BT_COEXIST), y)
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_BT_COEXIST' $(src)/include/autoconf.h 2>/dev/null && echo y),)
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_LPS_LCLK' $(src)/include/autoconf.h 2>/dev/null && echo y),)
endif
_rust_cfg_lps_pg :=
ifneq ($(filter -DCONFIG_LPS_PG,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_lps_pg := y
endif
ifneq ($(_rust_cfg_lps_pg),)
rustflags-y += --cfg config_lps_pg
endif
_rust_cfg_fw_multi_port :=
ifneq ($(filter -DCONFIG_FW_MULTI_PORT_SUPPORT,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_fw_multi_port := y
endif
# hal_ic_cfg.h only defines CONFIG_FW_MULTI_PORT_SUPPORT under concurrent mode on these chips.
_rust_hw_fw_multi_port :=
ifneq ($(filter y,$(CONFIG_RTL8822B) $(CONFIG_RTL8822C) $(CONFIG_RTL8821C) $(CONFIG_RTL8814B) $(CONFIG_RTL8723F)),)
_rust_hw_fw_multi_port := y
endif
ifeq ($(_rust_hw_fw_multi_port),y)
ifneq ($(filter -DCONFIG_CONCURRENT_MODE,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_fw_multi_port := y
endif
endif
ifneq ($(_rust_cfg_fw_multi_port),)
rustflags-y += --cfg config_fw_multi_port_support
endif
# rust-objects-hal-com-c runs outside KERNELRELEASE; detect multi-port for L1 OLD refs.
_rust_cfg_fw_multi_port_l1 :=
ifeq ($(_rust_cfg_fw_multi_port),y)
_rust_cfg_fw_multi_port_l1 := y
endif
ifneq ($(filter -DCONFIG_FW_MULTI_PORT_SUPPORT,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_fw_multi_port_l1 := y
endif
ifneq ($(filter -DCONFIG_CONCURRENT_MODE,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_fw_multi_port_l1 := y
endif
_rust_cfg_fw_offload_param_init :=
ifneq ($(filter -DCONFIG_FW_OFFLOAD_PARAM_INIT,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_fw_offload_param_init := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_FW_OFFLOAD_PARAM_INIT\b' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_fw_offload_param_init := y
endif
ifneq ($(_rust_cfg_fw_offload_param_init),)
rustflags-y += --cfg config_fw_offload_param_init
endif
_rust_cfg_dbg_fw_debug_msg_pkt :=
ifneq ($(filter -DDBG_FW_DEBUG_MSG_PKT,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_dbg_fw_debug_msg_pkt := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+DBG_FW_DEBUG_MSG_PKT\b' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_dbg_fw_debug_msg_pkt := y
endif
ifneq ($(_rust_cfg_dbg_fw_debug_msg_pkt),)
rustflags-y += --cfg dbg_fw_debug_msg_pkt
endif
_rust_cfg_wow_keep_alive_pattern :=
ifneq ($(filter -DCONFIG_WOW_KEEP_ALIVE_PATTERN,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_wow_keep_alive_pattern := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_WOW_KEEP_ALIVE_PATTERN\b' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_wow_keep_alive_pattern := y
endif
ifeq ($(CONFIG_WOW_KEEP_ALIVE_PATTERN), y)
_rust_cfg_wow_keep_alive_pattern := y
endif
ifneq ($(_rust_cfg_wow_keep_alive_pattern),)
rustflags-y += --cfg config_wow_keep_alive_pattern
endif
_rust_cfg_p2p_wowlan :=
ifneq ($(filter -DCONFIG_P2P_WOWLAN,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_p2p_wowlan := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_P2P_WOWLAN\b' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_p2p_wowlan := y
endif
ifeq ($(CONFIG_P2P_WOWLAN), y)
_rust_cfg_p2p_wowlan := y
endif
ifneq ($(_rust_cfg_p2p_wowlan),)
rustflags-y += --cfg config_p2p_wowlan
endif
_rust_cfg_wowlan :=
ifeq ($(CONFIG_WOWLAN), y)
_rust_cfg_wowlan := y
endif
ifneq ($(filter -DCONFIG_WOWLAN,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_wowlan := y
endif
ifneq ($(_rust_cfg_wowlan),)
rustflags-y += --cfg config_wowlan
endif
_rust_hw_gtk_ol :=
ifneq ($(filter y,$(CONFIG_RTL8822B) $(CONFIG_RTL8822C) $(CONFIG_RTL8814B) $(CONFIG_RTL8723F)),)
_rust_hw_gtk_ol := y
endif
_rust_cfg_gtk_ol :=
ifneq ($(filter -DCONFIG_GTK_OL,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_gtk_ol := y
endif
ifeq ($(_rust_hw_gtk_ol),y)
ifneq ($(_rust_cfg_wowlan),)
_rust_cfg_gtk_ol := y
endif
endif
ifneq ($(_rust_cfg_gtk_ol),)
rustflags-y += --cfg config_gtk_ol
endif
ifeq ($(CONFIG_PNO_SUPPORT), y)
rustflags-y += --cfg config_pno_support
endif
_rust_cfg_gpio_wakeup :=
ifeq ($(CONFIG_GPIO_WAKEUP), y)
_rust_cfg_gpio_wakeup := y
endif
ifneq ($(filter -DCONFIG_GPIO_WAKEUP,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_gpio_wakeup := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_GPIO_WAKEUP\b' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_gpio_wakeup := y
endif
ifneq ($(_rust_cfg_gpio_wakeup),)
rustflags-y += --cfg config_gpio_wakeup
endif
_rust_cfg_gpio_api :=
ifeq ($(CONFIG_GPIO_API), y)
_rust_cfg_gpio_api := y
endif
ifneq ($(filter -DCONFIG_GPIO_API,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_gpio_api := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_GPIO_API\b' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_gpio_api := y
endif
ifneq ($(_rust_cfg_gpio_api),)
rustflags-y += --cfg config_gpio_api
endif
_rust_cfg_rtl8821a :=
ifeq ($(CONFIG_RTL8821A), y)
_rust_cfg_rtl8821a := y
endif
ifneq ($(filter -DCONFIG_RTL8821A,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_rtl8821a := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_RTL8821A\b' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_rtl8821a := y
endif
ifneq ($(_rust_cfg_rtl8821a),)
rustflags-y += --cfg config_rtl8821a
endif
_rust_cfg_sdio_hci :=
ifeq ($(CONFIG_SDIO_HCI), y)
_rust_cfg_sdio_hci := y
endif
ifneq ($(filter -DCONFIG_SDIO_HCI,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_sdio_hci := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_SDIO_HCI\b' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_sdio_hci := y
endif
ifneq ($(_rust_cfg_sdio_hci),)
rustflags-y += --cfg config_sdio_hci
endif
_rust_cfg_lps_1t1r :=
ifneq ($(filter -DCONFIG_LPS_1T1R,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_lps_1t1r := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_LPS_1T1R\b' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_lps_1t1r := y
endif
ifeq ($(CONFIG_LPS_1T1R), y)
_rust_cfg_lps_1t1r := y
endif
ifeq ($(CONFIG_RTL8822C), y)
ifneq ($(filter -DCONFIG_LPS,$(ccflags-y)),)
_rust_cfg_lps_1t1r := y
endif
endif
_rust_cfg_support_dynamic_txpwr :=
ifneq ($(filter -DCONFIG_SUPPORT_DYNAMIC_TXPWR,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_support_dynamic_txpwr := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_SUPPORT_DYNAMIC_TXPWR\b' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_support_dynamic_txpwr := y
endif
ifeq ($(CONFIG_RTL8822C), y)
_rust_cfg_support_dynamic_txpwr := y
endif
ifneq ($(_rust_cfg_support_dynamic_txpwr),)
rustflags-y += --cfg CONFIG_SUPPORT_DYNAMIC_TXPWR
endif
HAL_DM_L1_DYNTPWR_REF := $(if $(_rust_cfg_support_dynamic_txpwr),tests/host/hal/hal_dm_dyntxpwr_l1_ref.o,)
_rust_cfg_dynamic_soml :=
ifneq ($(filter -DCONFIG_DYNAMIC_SOML,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_dynamic_soml := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_DYNAMIC_SOML\b' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_dynamic_soml := y
endif
# Do not force -DCONFIG_DYNAMIC_SOML for RTL8822B. hal_ic_cfg.h never defines
# it. Injecting it grows embedded registry_priv (and therefore _ADAPTER) by 8
# bytes and turns adaptive SOML on: rtw_dynamic_soml_en defaults to 1, so
# hal init hooks ODM_CMNINFO_ADAPTIVE_SOML and the watchdog calls
# phydm_somlrxhp_setting. Opt in with -DCONFIG_DYNAMIC_SOML or autoconf.h.
ifneq ($(_rust_cfg_dynamic_soml),)
rustflags-y += --cfg config_dynamic_soml
endif
HAL_DM_L1_DYN_SOML_REF := tests/host/hal/hal_dm_dyn_soml_l1_ref.o
ifneq ($(_rust_cfg_lps_1t1r),)
rustflags-y += --cfg config_lps_1t1r
endif
_rust_cfg_resume_wq :=
ifneq ($(filter -DCONFIG_RESUME_IN_WORKQUEUE,$(ccflags-y)),)
_rust_cfg_resume_wq := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_RESUME_IN_WORKQUEUE\b' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_resume_wq := y
endif
ifneq ($(_rust_cfg_resume_wq),)
rustflags-y += --cfg resume_wq
endif
_rust_cfg_early_suspend :=
ifneq ($(filter -DCONFIG_HAS_EARLYSUSPEND,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_early_suspend := y
endif
ifeq ($(CONFIG_HAS_EARLYSUSPEND), y)
_rust_cfg_early_suspend := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_HAS_EARLYSUSPEND\b' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_early_suspend := y
endif
ifneq ($(_rust_cfg_early_suspend),)
rustflags-y += --cfg early_suspend
endif
_rust_cfg_android_power :=
ifneq ($(filter -DCONFIG_ANDROID_POWER,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_android_power := y
endif
ifeq ($(CONFIG_ANDROID_POWER), y)
_rust_cfg_android_power := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_ANDROID_POWER\b' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_android_power := y
endif
ifneq ($(_rust_cfg_android_power),)
rustflags-y += --cfg android_power
endif
# FX-07: MCC phydm offload follows chip blocks in hal_ic_cfg.h (not all MCC_MODE builds).
_rust_cfg_mcc_phydm_offload :=
ifeq ($(CONFIG_MCC_MODE), y)
ifneq ($(filter y,$(CONFIG_RTL8822B) $(CONFIG_RTL8822C) $(CONFIG_RTL8814B) $(CONFIG_RTL8723F)),)
_rust_cfg_mcc_phydm_offload := y
endif
endif
ifneq ($(filter -DCONFIG_MCC_PHYDM_OFFLOAD,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_mcc_phydm_offload := y
endif
ifneq ($(_rust_cfg_mcc_phydm_offload),)
rustflags-y += --cfg config_mcc_phydm_offload
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_WMMPS_STA' $(src)/include/autoconf.h 2>/dev/null && echo y),)
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_P2P_PS' $(src)/include/autoconf.h 2>/dev/null && echo y),)
rustflags-y += --cfg config_p2p_ps
endif
ifneq ($(filter -DCONFIG_P2P_PS,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
rustflags-y += --cfg config_p2p_ps
endif
# hal_ic_cfg.h defines CONFIG_P2P_PS_NOA_USE_MACID_SLEEP for 8822B (etc.) when
# CONFIG_P2P_PS is on; it is not always mirrored into autoconf.h.
ifeq ($(CONFIG_RTL8822B), y)
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_P2P_PS' $(src)/include/autoconf.h 2>/dev/null && echo y),)
rustflags-y += --cfg config_p2p_ps_noa_use_macid_sleep
else ifneq ($(filter -DCONFIG_P2P_PS,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
rustflags-y += --cfg config_p2p_ps_noa_use_macid_sleep
endif
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_P2P_PS_NOA_USE_MACID_SLEEP' $(src)/include/autoconf.h 2>/dev/null && echo y),)
rustflags-y += --cfg config_p2p_ps_noa_use_macid_sleep
endif
ifneq ($(filter -DCONFIG_P2P_PS_NOA_USE_MACID_SLEEP,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
rustflags-y += --cfg config_p2p_ps_noa_use_macid_sleep
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_80211AC_VHT' $(src)/include/autoconf.h 2>/dev/null && echo y),)
rustflags-y += --cfg config_80211ac_vht
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_80211N_HT' $(src)/include/autoconf.h 2>/dev/null && echo y),)
rustflags-y += --cfg config_80211n_ht
endif
rustflags-y += --cfg rust_sta_mgt_stctl
rustflags-y += --cfg rust_sta_mgt_lookup
rustflags-y += --cfg rust_sta_mgt_alloc
rustflags-y += --cfg rust_sta_mgt_free
rustflags-y += --cfg rust_ap_sta_ie
rustflags-y += --cfg rust_ap_sta_ie_sec
rustflags-y += --cfg rust_ap_sta_alive
rustflags-y += --cfg rust_ap_expire_asoc
# Match core/rtw_ap_expire_asoc.c: clear under_exist_checking when
# !CONFIG_ACTIVE_KEEP_ALIVE_CHECK && CONFIG_80211N_HT
ifeq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_ACTIVE_KEEP_ALIVE_CHECK' $(src)/include/autoconf.h 2>/dev/null && echo y),)
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_80211N_HT' $(src)/include/autoconf.h 2>/dev/null && echo y),)
rustflags-y += --cfg expire_asoc_clear_under_exist_checking
endif
endif
rustflags-y += --cfg rust_ap_expire_auth
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_ATMEL_RC_PATCH' $(src)/include/autoconf.h 2>/dev/null && echo y),)
rustflags-y += --cfg config_atmel_rc_patch
endif
rustflags-y += --cfg rust_ap_aka_chk
rustflags-y += --cfg rust_ap_rf18_restore
rustflags-y += --cfg rust_ap_expire_timeout
rustflags-y += --cfg rust_ap_rest
rustflags-y += --cfg rust_ap_bcn_ie
rustflags-y += --cfg rust_ap_bmc_update
rustflags-y += --cfg rust_ap_bcn_update
# W3-81 PR4: match C #if CONFIG_INTERRUPT_BASED_TXBCN || CONFIG_PCI_HCI (WPS fwstate).
ifneq ($(filter -DCONFIG_INTERRUPT_BASED_TXBCN,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
rustflags-y += --cfg config_interrupt_based_txbcn
else ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_INTERRUPT_BASED_TXBCN(\s|$$|/\*)' $(src)/include/autoconf.h 2>/dev/null && echo y),)
rustflags-y += --cfg config_interrupt_based_txbcn
endif
ifeq ($(CONFIG_PCI_HCI), y)
rustflags-y += --cfg config_pci_hci
endif
ifeq ($(CONFIG_USB_HCI), y)
endif
ifneq ($(filter -DCONFIG_PCI_HCI,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
rustflags-y += --cfg config_pci_hci
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_PCI_HCI(\s|$$|/\*)' $(src)/include/autoconf.h 2>/dev/null && echo y),)
rustflags-y += --cfg config_pci_hci
endif
ifneq ($(filter -DCONFIG_BMC_TX_LOW_RATE,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
rustflags-y += --cfg bmc_tx_low_rate
endif
rustflags-y += --cfg rust_rf_op_class_pref
rustflags-y += --cfg rust_rf_op_class_dump
rustflags-y += --cfg rust_rf_dump_txpwr_lmt
rustflags-y += --cfg rust_rf_kfree_tx_gain
rustflags-y += --cfg rust_cmd_priv
rustflags-y += --cfg rust_cmd_queue
rustflags-y += --cfg rust_cmd_thread
# Match C #ifdef CONFIG_RTW_DEBUG (Makefile CONFIG_RTW_DEBUG=y, autoconf.h, or -D on ccflags).
_rust_cfg_rtw_debug :=
ifeq ($(CONFIG_RTW_DEBUG), y)
_rust_cfg_rtw_debug := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_RTW_DEBUG' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_rtw_debug := y
endif
ifneq ($(filter -DCONFIG_RTW_DEBUG,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_rtw_debug := y
endif
ifneq ($(_rust_cfg_rtw_debug),)
rustflags-y += --cfg config_rtw_debug
endif
# W3-131: dump_drv_cfg part 1 in rust/rtw_debug.rs
ifneq ($(filter y,$(CONFIG_PROC_DEBUG) $(shell grep -Eq '^\s*#\s*define\s+CONFIG_PROC_DEBUG' $(src)/include/autoconf.h 2>/dev/null && echo y)),)
rustflags-y += --cfg config_proc_debug
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_SUPPORT_FIFO_DUMP' $(src)/include/autoconf.h 2>/dev/null && echo y),)
rustflags-y += --cfg config_support_fifo_dump
endif
# W3-219 / FX-05: beacon-count confirm is optional. Do not force
# -DCONFIG_BCN_CNT_CONFIRM_HDL from CONFIG_PROC_DEBUG. Rust reads _ADAPTER
# fields via C-exported offsetof (core/rtw_wlan_util.c), so layout tracks
# autoconf/ccflags automatically. Rust --cfg follows an explicit define only.
_rust_cfg_bcn_cnt_confirm_hdl :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_BCN_CNT_CONFIRM_HDL' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_bcn_cnt_confirm_hdl := y
endif
ifneq ($(filter -DCONFIG_BCN_CNT_CONFIRM_HDL,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_bcn_cnt_confirm_hdl := y
endif
ifneq ($(_rust_cfg_bcn_cnt_confirm_hdl),)
rustflags-y += --cfg config_bcn_cnt_confirm_hdl
endif
_rust_cfg_ctrl_txss_by_tp :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_CTRL_TXSS_BY_TP' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_ctrl_txss_by_tp := y
endif
ifneq ($(filter -DCONFIG_CTRL_TXSS_BY_TP,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_ctrl_txss_by_tp := y
endif
ifneq ($(_rust_cfg_ctrl_txss_by_tp),)
rustflags-y += --cfg config_ctrl_txss_by_tp
endif
HAL_DM_L1_TRX_CFG_REF := $(if $(_rust_cfg_ctrl_txss_by_tp),tests/host/hal/hal_dm_phydm_trx_cfg_l1_ref.o,)
_rust_cfg_dbg_ctrl_txss :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+DBG_CTRL_TXSS' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_dbg_ctrl_txss := y
endif
ifneq ($(filter -DDBG_CTRL_TXSS,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_dbg_ctrl_txss := y
endif
ifneq ($(_rust_cfg_dbg_ctrl_txss),)
rustflags-y += --cfg config_dbg_ctrl_txss
endif
_rust_cfg_lps_chk_by_tp :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_LPS_CHK_BY_TP' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_lps_chk_by_tp := y
endif
ifneq ($(filter -DCONFIG_LPS_CHK_BY_TP,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_lps_chk_by_tp := y
endif
ifneq ($(_rust_cfg_lps_chk_by_tp),)
rustflags-y += --cfg config_lps_chk_by_tp
endif
_rust_cfg_dbg_rf_cal :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_DBG_RF_CAL' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_dbg_rf_cal := y
endif
ifneq ($(filter -DCONFIG_DBG_RF_CAL,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_dbg_rf_cal := y
endif
ifneq ($(_rust_cfg_dbg_rf_cal),)
rustflags-y += --cfg config_dbg_rf_cal
endif
_rust_cfg_power_saving :=
ifeq ($(CONFIG_POWER_SAVING), y)
_rust_cfg_power_saving := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_POWER_SAVING\b' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_power_saving := y
endif
ifneq ($(filter -DCONFIG_POWER_SAVING,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_power_saving := y
endif
ifneq ($(_rust_cfg_power_saving),)
endif
ifeq ($(CONFIG_SDIO_TX_ENABLE_AVAL_INT), y)
rustflags-y += --cfg config_sdio_tx_enable_aval_int
endif
_rust_cfg_dbg_rx_counter_dump :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+DBG_RX_COUNTER_DUMP' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_dbg_rx_counter_dump := y
endif
ifneq ($(filter -DDBG_RX_COUNTER_DUMP,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_dbg_rx_counter_dump := y
endif
ifneq ($(_rust_cfg_dbg_rx_counter_dump),)
rustflags-y += --cfg config_dbg_rx_counter_dump
endif
_rust_cfg_dbg_txbd_desc_dump :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+DBG_TXBD_DESC_DUMP' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_dbg_txbd_desc_dump := y
endif
ifneq ($(filter -DDBG_TXBD_DESC_DUMP,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_dbg_txbd_desc_dump := y
endif
ifneq ($(_rust_cfg_dbg_txbd_desc_dump),)
rustflags-y += --cfg dbg_txbd_desc_dump
endif
_rust_cfg_dbg_config_error_detect :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+DBG_CONFIG_ERROR_DETECT' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_dbg_config_error_detect := y
endif
ifneq ($(filter -DDBG_CONFIG_ERROR_DETECT,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_dbg_config_error_detect := y
endif
ifneq ($(_rust_cfg_dbg_config_error_detect),)
rustflags-y += --cfg dbg_config_error_detect
endif
_rust_cfg_config_syson_indirect_access :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_SYSON_INDIRECT_ACCESS' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_config_syson_indirect_access := y
endif
ifneq ($(filter -DCONFIG_SYSON_INDIRECT_ACCESS,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_config_syson_indirect_access := y
endif
ifneq ($(_rust_cfg_config_syson_indirect_access),)
rustflags-y += --cfg config_syson_indirect_access
endif
_rust_cfg_config_iol :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_IOL' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_config_iol := y
endif
ifneq ($(filter -DCONFIG_IOL,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_config_iol := y
endif
ifneq ($(_rust_cfg_config_iol),)
rustflags-y += --cfg config_iol
endif
_rust_cfg_xmit_thread_mode :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_XMIT_THREAD_MODE' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_xmit_thread_mode := y
endif
ifneq ($(filter -DCONFIG_XMIT_THREAD_MODE,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_xmit_thread_mode := y
endif
ifneq ($(_rust_cfg_xmit_thread_mode),)
rustflags-y += --cfg config_xmit_thread_mode
endif
_rust_cfg_recv_thread_mode :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_RECV_THREAD_MODE' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_recv_thread_mode := y
endif
ifneq ($(filter -DCONFIG_RECV_THREAD_MODE,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_recv_thread_mode := y
endif
ifneq ($(_rust_cfg_recv_thread_mode),)
rustflags-y += --cfg config_recv_thread_mode
endif
# W4-87: CONFIG_RTW_MGMT_QUEUE is enabled by default in include/drv_conf.h (#ifndef … #define).
# T21 (rust/generated_cfgs) tracks the effective preprocessor set; this block mirrors
# explicit -D on ccflags. Do not mirror -U: drv_conf.h re-defines the macro after -U,
# which would clear the Rust cfg while C still sees CONFIG_RTW_MGMT_QUEUE.
_rust_cfg_rtw_mgmt_queue := y
ifneq ($(filter -DCONFIG_RTW_MGMT_QUEUE%,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_rtw_mgmt_queue := y
endif
ifneq ($(_rust_cfg_rtw_mgmt_queue),)
rustflags-y += --cfg config_rtw_mgmt_queue
endif
_rust_cfg_rf4ce_coexist :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_RF4CE_COEXIST' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_rf4ce_coexist := y
endif
ifneq ($(filter -DCONFIG_RF4CE_COEXIST,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_rf4ce_coexist := y
endif
_rust_cfg_bt_coexist :=
ifeq ($(CONFIG_BT_COEXIST), y)
_rust_cfg_bt_coexist := y
endif
ifneq ($(filter -DCONFIG_BT_COEXIST,$(ccflags-y)),)
_rust_cfg_bt_coexist := y
endif
ifneq ($(_rust_cfg_rf4ce_coexist),)
ifneq ($(_rust_cfg_bt_coexist),)
rustflags-y += --cfg config_rf4ce_coexist
endif
endif
_rust_cfg_find_best_channel :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_FIND_BEST_CHANNEL' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_find_best_channel := y
endif
ifneq ($(_rust_cfg_find_best_channel),)
endif
_rust_cfg_dbg_memory_leak :=
ifneq ($(filter -DDBG_MEMORY_LEAK,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_dbg_memory_leak := y
endif
ifneq ($(_rust_cfg_dbg_memory_leak),)
rustflags-y += --cfg dbg_memory_leak
endif
_rust_cfg_support_static_smps :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_SUPPORT_STATIC_SMPS' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_support_static_smps := y
endif
ifneq ($(filter -DCONFIG_SUPPORT_STATIC_SMPS,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_support_static_smps := y
endif
ifneq ($(_rust_cfg_support_static_smps),)
rustflags-y += --cfg config_support_static_smps
endif
_rust_cfg_rtw_simple_config :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+RTW_SIMPLE_CONFIG' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_rtw_simple_config := y
endif
ifneq ($(filter -DRTW_SIMPLE_CONFIG,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_rtw_simple_config := y
endif
ifneq ($(_rust_cfg_rtw_simple_config),)
rustflags-y += --cfg rtw_simple_config
endif
_rust_cfg_dbg_xmit_block :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+DBG_XMIT_BLOCK' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_dbg_xmit_block := y
endif
ifneq ($(filter -DDBG_XMIT_BLOCK,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_dbg_xmit_block := y
endif
ifneq ($(_rust_cfg_dbg_xmit_block),)
rustflags-y += --cfg dbg_xmit_block
endif
_rust_cfg_dbg_counter :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_DBG_COUNTER' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_dbg_counter := y
endif
ifneq ($(filter -DCONFIG_DBG_COUNTER,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_dbg_counter := y
endif
ifneq ($(_rust_cfg_dbg_counter),)
rustflags-y += --cfg config_dbg_counter
endif
# CONFIG_DFS defaults to 1 in include/drv_conf.h (#define), not a Makefile y var.
ifneq ($(filter -DCONFIG_REGD_SRC_FROM_OS,$(ccflags-y) $(USER_EXTRA_CFLAGS)),)
rustflags-y += --cfg regd_src_from_os
endif
# Pair C -DRTW_CONFIG_RFREG18_WA with Rust expire_timeout orchestrator (W3-82 PR20).
ifneq ($(filter -DRTW_CONFIG_RFREG18_WA,$(ccflags-y) $(USER_EXTRA_CFLAGS)),)
rustflags-y += --cfg rtw_config_rfreg18_wa
endif
ifneq ($(filter -DCONFIG_RF_POWER_TRIM,$(ccflags-y) $(USER_EXTRA_CFLAGS)),)
rustflags-y += --cfg rf_power_trim
endif
# W4-39/W4-124: tx_aclt Rust cfg matches hal_com_rest.c #if CONFIG_TX_AC_LIFETIME
ifneq ($(filter -DCONFIG_TX_AC_LIFETIME=0,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
else
rustflags-y += --cfg config_tx_ac_lifetime
endif
_rust_cfg_tx_aclt_set_l1 :=
ifneq ($(filter -DCONFIG_TX_AC_LIFETIME=0,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
else ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_TX_AC_LIFETIME\s+0' $(src)/include/drv_conf.h 2>/dev/null && echo y),)
else
_rust_cfg_tx_aclt_set_l1 := y
endif
HAL_COM_L1_TX_ACLT_SET_REF := $(if $(_rust_cfg_tx_aclt_set_l1),tests/host/hal/hal_com_tx_aclt_set_l1_ref.o,)
ifneq ($(filter -DCONFIG_PLATFORM_INTEL_BYT,$(ccflags-y) $(USER_EXTRA_CFLAGS)),)
rustflags-y += --cfg CONFIG_PLATFORM_INTEL_BYT
endif
ifneq ($(filter -DDBG_IO,$(ccflags-y) $(USER_EXTRA_CFLAGS)),)
rustflags-y += --cfg dbg_io
endif
ifneq ($(filter -DROKU_PRIVATE,$(ccflags-y) $(USER_EXTRA_CFLAGS)),)
rustflags-y += --cfg roku_private
endif
ifeq ($(CONFIG_RTW_80211K), y)
rustflags-y += --cfg rtw_80211k
endif
# Match C #ifdef CONFIG_FW_HANDLE_TXBCN + CONFIG_SUPPORT_MULTI_BCN (drv_conf.h:
# IFACE_NUMBER > 2 under CONFIG_AP_MODE, plus CONFIG_HWMPCAP_GEN2 for 8822B).
ifneq ($(_config_iface_gt2),)
CONFIG_SUPPORT_MULTI_BCN := y
endif
ifneq ($(filter -DCONFIG_FW_HANDLE_TXBCN,$(ccflags-y) $(USER_EXTRA_CFLAGS)),)
CONFIG_FW_HANDLE_TXBCN := y
endif
ifeq ($(CONFIG_RTL8822B), y)
ifeq ($(CONFIG_SUPPORT_MULTI_BCN), y)
CONFIG_FW_HANDLE_TXBCN := y
endif
endif
ifeq ($(CONFIG_FW_HANDLE_TXBCN), y)
rustflags-y += --cfg fw_handle_txbcn
endif
ifneq ($(filter -DCONFIG_BMC_TX_RATE_SELECT,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
rustflags-y += --cfg bmc_tx_rate_select
endif
ifneq ($(filter -DCONFIG_SUPPORT_TRX_SHARED,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
rustflags-y += --cfg CONFIG_SUPPORT_TRX_SHARED
endif
ifeq ($(CONFIG_USB_HCI), y)
endif
# Optional: enable via make CONFIG_USB_SUPPORT_ASYNC_VDN_REQ=y or uncomment in autoconf.h (W4-37).
ifeq ($(CONFIG_USB_SUPPORT_ASYNC_VDN_REQ), y)
EXTRA_CFLAGS += -DCONFIG_USB_SUPPORT_ASYNC_VDN_REQ
rustflags-y += --cfg CONFIG_USB_SUPPORT_ASYNC_VDN_REQ
else ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_USB_SUPPORT_ASYNC_VDN_REQ' $(src)/include/autoconf.h 2>/dev/null && echo y),)
EXTRA_CFLAGS += -DCONFIG_USB_SUPPORT_ASYNC_VDN_REQ
rustflags-y += --cfg CONFIG_USB_SUPPORT_ASYNC_VDN_REQ
endif
$(MODULE_NAME)-y += rust/hal_com.o
$(MODULE_NAME)-y += rust/hal_halmac.o
$(MODULE_NAME)-y += rust/hal_intf.o
_rust_cfg_rf_shadow_rw :=
ifneq ($(filter -DCONFIG_RF_SHADOW_RW,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_rf_shadow_rw := y
endif
ifneq ($(_rust_cfg_rf_shadow_rw),)
rustflags-y += --cfg config_rf_shadow_rw
endif
ifeq ($(CONFIG_RTL8192F), y)
rustflags-y += --cfg CONFIG_RTL8192F
endif
ifneq ($(filter -DCONFIG_RTL8192F,$(ccflags-y)),)
rustflags-y += --cfg CONFIG_RTL8192F
endif
ifeq ($(CONFIG_RTL8812A), y)
rustflags-y += --cfg CONFIG_RTL8812A
endif
ifneq ($(filter -DCONFIG_RTL8812A,$(ccflags-y)),)
rustflags-y += --cfg CONFIG_RTL8812A
endif
ifeq ($(CONFIG_RTL8192E), y)
rustflags-y += --cfg CONFIG_RTL8192E
endif
ifneq ($(filter -DCONFIG_RTL8192E,$(ccflags-y)),)
rustflags-y += --cfg CONFIG_RTL8192E
endif
# W4-77: match C #ifdef RTW_HALMAC from include/autoconf.h
ifneq ($(shell grep -Eq '^\s*#\s*define\s+RTW_HALMAC' $(src)/include/autoconf.h 2>/dev/null && echo y),)
rustflags-y += --cfg config_rtw_halmac
endif
# W4-134: MSR get/set kernel swap (HALMAC profile).
_rust_cfg_hal_com_msr_l1 :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+RTW_HALMAC' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_hal_com_msr_l1 := y
endif
HAL_COM_L1_MSR_REF := $(if $(_rust_cfg_hal_com_msr_l1),tests/host/hal/hal_com_msr_l1_ref.o,)
# FX-07: hal_com C2H leaf cfgs (see fix-06).
_rust_cfg_rtw_customer_str :=
ifneq ($(filter -DCONFIG_RTW_CUSTOMER_STR,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_rtw_customer_str := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_RTW_CUSTOMER_STR\b' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_rtw_customer_str := y
endif
ifneq ($(filter y,$(CONFIG_RTL8723D) $(CONFIG_RTL8188F) $(CONFIG_RTL8188GTV)),)
_rust_cfg_rtw_customer_str := y
endif
ifneq ($(_rust_cfg_rtw_customer_str),)
rustflags-y += --cfg config_rtw_customer_str
endif
# W4-118: REQ PER report H2C. hal_ic_cfg.h defines RTW_PER_CMD_SUPPORT_FW only
# under CONFIG_RTW_MESH for 8822B/8822C/8814B/8723F. Do not add
# -DRTW_PER_CMD_SUPPORT_FW to ccflags-y: that compiles the C2H 0x2c handler
# into every non-mesh 8822BU build.
_rust_cfg_rtw_per_cmd_fw :=
ifneq ($(filter -DRTW_PER_CMD_SUPPORT_FW,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_rtw_per_cmd_fw := y
endif
_rust_cfg_mesh_for_per :=
ifneq ($(filter -DCONFIG_RTW_MESH,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_mesh_for_per := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_RTW_MESH\b' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_mesh_for_per := y
endif
ifeq ($(CONFIG_RTW_MESH), y)
_rust_cfg_mesh_for_per := y
endif
ifneq ($(_rust_cfg_mesh_for_per),)
ifneq ($(filter y,$(CONFIG_RTL8822B) $(CONFIG_RTL8822C) $(CONFIG_RTL8814B) $(CONFIG_RTL8723F)),)
_rust_cfg_rtw_per_cmd_fw := y
endif
endif
ifneq ($(_rust_cfg_rtw_per_cmd_fw),)
rustflags-y += --cfg rtw_per_cmd_support_fw
endif
HAL_COM_L1_REQ_PER_RPT := $(if $(_rust_cfg_rtw_per_cmd_fw),tests/host/hal/hal_com_req_per_rpt_l1_ref.o,)
HAL_COM_L1_DFT_PORT := $(if $(_rust_cfg_fw_multi_port_l1),tests/host/hal/hal_com_dft_port_l1_ref.o,)
HAL_COM_L1_PS_RSVD := $(if $(_rust_cfg_fw_multi_port_l1),tests/host/hal/hal_com_ps_rsvd_l1_ref.o,)
HAL_COM_L1_BTC_WL_PORT :=
ifeq ($(_rust_cfg_fw_multi_port),y)
ifeq ($(_rust_cfg_bt_coexist),y)
HAL_COM_L1_BTC_WL_PORT := tests/host/hal/hal_com_btc_port_l1_ref.o
endif
endif
_rust_cfg_rtw_mac_hidden_rpt :=
ifneq ($(filter -DCONFIG_RTW_MAC_HIDDEN_RPT,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_rtw_mac_hidden_rpt := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_RTW_MAC_HIDDEN_RPT\b' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_rtw_mac_hidden_rpt := y
endif
ifneq ($(filter y,$(CONFIG_RTL8192F) $(CONFIG_RTL8723D) $(CONFIG_RTL8703B) $(CONFIG_RTL8188F) $(CONFIG_RTL8188GTV) $(CONFIG_RTL8822B) $(CONFIG_RTL8822C) $(CONFIG_RTL8723F)),)
_rust_cfg_rtw_mac_hidden_rpt := y
endif
ifneq ($(_rust_cfg_rtw_mac_hidden_rpt),)
endif
# FX-07: USB HAL cfgs mirror ccflags/autoconf (hal_usb.rs).
_rust_cfg_usb_int_in_pipe :=
ifneq ($(filter -DCONFIG_USB_INTERRUPT_IN_PIPE,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_usb_int_in_pipe := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_USB_INTERRUPT_IN_PIPE\b' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_usb_int_in_pipe := y
endif
ifneq ($(_rust_cfg_usb_int_in_pipe),)
rustflags-y += --cfg CONFIG_USB_INTERRUPT_IN_PIPE
endif
_rust_cfg_prealloc_recv_skb :=
ifneq ($(filter -DCONFIG_PREALLOC_RECV_SKB,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_prealloc_recv_skb := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_PREALLOC_RECV_SKB\b' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_prealloc_recv_skb := y
endif
ifneq ($(_rust_cfg_prealloc_recv_skb),)
endif
_rust_cfg_prealloc_rx_skb_buffer :=
ifneq ($(filter -DCONFIG_PREALLOC_RX_SKB_BUFFER,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_prealloc_rx_skb_buffer := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_PREALLOC_RX_SKB_BUFFER\b' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_prealloc_rx_skb_buffer := y
endif
ifneq ($(_rust_cfg_prealloc_rx_skb_buffer),)
rustflags-y += --cfg CONFIG_PREALLOC_RX_SKB_BUFFER
endif
_rust_cfg_usb_buffer_alloc_rx :=
ifneq ($(filter -DCONFIG_USE_USB_BUFFER_ALLOC_RX,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_usb_buffer_alloc_rx := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_USE_USB_BUFFER_ALLOC_RX\b' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_usb_buffer_alloc_rx := y
endif
ifneq ($(_rust_cfg_usb_buffer_alloc_rx),)
endif
$(MODULE_NAME)-y += rust/hal_phy.o
ifeq ($(CONFIG_USB_HCI), y)
$(MODULE_NAME)-y += rust/hal_usb.o
endif
$(MODULE_NAME)-y += rust/hal_dm.o
$(MODULE_NAME)-y += rust/rtw_chplan.o
$(MODULE_NAME)-y += rust/rtw_chplan_rest.o
$(MODULE_NAME)-y += rust/rtw_io_rest.o
$(MODULE_NAME)-y += rust/rtw_rf_rest.o
$(MODULE_NAME)-y += rust/rtw_swcrypto.o
$(MODULE_NAME)-y += rust/rtw_ieee80211.o
$(MODULE_NAME)-y += rust/rtw_ieee80211_rest.o
$(MODULE_NAME)-y += rust/rtw_security.o
$(MODULE_NAME)-y += rust/rtw_security_rest.o
$(MODULE_NAME)-y += rust/rtw_wlan_util.o
$(MODULE_NAME)-y += rust/rtw_rm_util.o
$(MODULE_NAME)-y += rust/rtw_vht.o
$(MODULE_NAME)-y += rust/rtw_sta_mgt.o
$(MODULE_NAME)-y += rust/rtw_sta_mgt_aid.o
$(MODULE_NAME)-y += rust/rtw_sta_mgt_stctl.o
$(MODULE_NAME)-y += rust/rtw_sta_mgt_lookup.o
$(MODULE_NAME)-y += rust/rtw_sta_mgt_alloc.o
$(MODULE_NAME)-y += rust/rtw_sta_mgt_free.o
$(MODULE_NAME)-y += rust/rtw_sta_mgt_free_init_kern.o
$(MODULE_NAME)-y += rust/rtw_sta_mgt_free_stainfo_kern.o
$(MODULE_NAME)-y += rust/rtw_sta_mgt_free_deinit_kern.o
$(MODULE_NAME)-y += rust/rtw_sta_mgt_free_bcmc_kern.o
$(MODULE_NAME)-y += rust/rtw_ap_sta_ie.o
$(MODULE_NAME)-y += rust/rtw_ap_sta_ie_sec.o
$(MODULE_NAME)-y += rust/rtw_ap_rest.o
$(MODULE_NAME)-y += rust/rtw_ap_bcn_ie.o
$(MODULE_NAME)-y += rust/rtw_ap_bmc_update_kern.o
$(MODULE_NAME)-y += rust/rtw_vht_build_kern.o
$(MODULE_NAME)-y += rust/rtw_ap_bcn_update_kern.o
$(MODULE_NAME)-y += rust/rtw_ap_bcn_dispatch.o
$(MODULE_NAME)-y += rust/rtw_ap_sta_alive.o
$(MODULE_NAME)-y += rust/rtw_ap_sta_ra.o
$(MODULE_NAME)-y += rust/rtw_ap_sta_info.o
$(MODULE_NAME)-y += rust/rtw_ap_sta_info_apmode.o
$(MODULE_NAME)-y += rust/rtw_ap_expire_asoc.o
$(MODULE_NAME)-y += rust/rtw_ap_expire_auth.o
$(MODULE_NAME)-y += rust/rtw_ap_aka_chk.o
$(MODULE_NAME)-y += rust/rtw_ap_rf18_restore.o
$(MODULE_NAME)-y += rust/rtw_ap_expire_timeout.o
$(MODULE_NAME)-y += rust/rtw_rf_op_class_pref.o
$(MODULE_NAME)-y += rust/rtw_rf_op_class_dump.o
$(MODULE_NAME)-y += rust/rtw_rf_dump_txpwr_lmt.o
$(MODULE_NAME)-y += rust/rtw_rf_kfree_tx_gain.o
$(MODULE_NAME)-y += rust/rtw_odm.o
$(MODULE_NAME)-y += rust/rtw_recv.o
$(MODULE_NAME)-y += rust/rtw_recv_sta_count.o
$(MODULE_NAME)-y += rust/rtw_recv_sta_validate.o
$(MODULE_NAME)-y += rust/rtw_recv_bh_dbg.o
$(MODULE_NAME)-y += rust/rtw_recv_ap_ps.o
$(MODULE_NAME)-y += rust/rtw_recv_signal.o
$(MODULE_NAME)-y += rust/rtw_xmit.o
$(MODULE_NAME)-y += rust/rtw_xmit_update_attrib_kern.o
$(MODULE_NAME)-y += rust/rtw_cmd_thread_kern.o
$(MODULE_NAME)-y += rust/rtw_iol_rest.o
$(MODULE_NAME)-y += rust/rtw_sreset.o
$(MODULE_NAME)-y += rust/rtw_btcoex_wifionly.o
$(MODULE_NAME)-y += rust/rtw_debug.o
$(MODULE_NAME)-y += rust/rtw_debug_sec_cam.o
$(MODULE_NAME)-y += rust/rtw_debug_tx_rx_dumps.o
$(MODULE_NAME)-y += rust/rtw_debug_reg_dump.o
$(MODULE_NAME)-y += rust/rtw_debug_regsty.o
$(MODULE_NAME)-y += rust/rtw_debug_adapters_status.o
$(MODULE_NAME)-y += core/rtw_debug_adapters_status_shim.o
$(MODULE_NAME)-y += rust/rtw_debug_proc.o
$(MODULE_NAME)-y += rust/rtw_debug_proc_ap.o
$(MODULE_NAME)-y += rust/rtw_debug_proc_trx.o
$(MODULE_NAME)-y += rust/rtw_debug_proc_rate.o
$(MODULE_NAME)-y += rust/rtw_debug_proc_rx_cnt.o
$(MODULE_NAME)-y += rust/rtw_debug_proc_ps.o
ifneq ($(_rust_cfg_power_saving),)
$(MODULE_NAME)-y += rust/rtw_debug_proc_ps_info.o
else ifneq ($(_rust_cfg_bcn_cnt_confirm_hdl),)
$(MODULE_NAME)-y += rust/rtw_debug_proc_ps_info.o
endif
$(MODULE_NAME)-y += rust/rtw_debug_proc_dbg_logs.o
$(MODULE_NAME)-y += rust/rtw_debug_proc_hw.o
$(MODULE_NAME)-y += rust/rtw_debug_proc_signal.o
$(MODULE_NAME)-y += rust/rtw_debug_proc_ampdu.o
$(MODULE_NAME)-y += rust/rtw_debug_proc_test.o
$(MODULE_NAME)-y += rust/rtw_debug_proc_ht.o
ifeq ($(CONFIG_WOWLAN), y)
$(MODULE_NAME)-y += rust/rtw_debug_proc_wow.o
else ifeq ($(CONFIG_GPIO_WAKEUP), y)
$(MODULE_NAME)-y += rust/rtw_debug_proc_wow.o
endif
ifneq ($(_rust_cfg_wow_keep_alive_pattern),)
$(MODULE_NAME)-y += rust/rtw_debug_proc_wow_keepalive.o
endif
ifneq ($(_rust_cfg_p2p_wowlan),)
$(MODULE_NAME)-y += rust/rtw_debug_proc_wow_p2p.o
endif
_rust_obj_debug_proc_amsdu :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_TX_AMSDU\b' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_obj_debug_proc_amsdu := y
endif
ifneq ($(filter -DCONFIG_TX_AMSDU,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_obj_debug_proc_amsdu := y
endif
ifneq ($(_rust_obj_debug_proc_amsdu),)
$(MODULE_NAME)-y += rust/rtw_debug_proc_amsdu.o
endif
$(MODULE_NAME)-y += rust/rtw_debug_proc_vht.o
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_TDLS\b' $(src)/include/autoconf.h 2>/dev/null && echo y),)
$(MODULE_NAME)-y += rust/rtw_debug_proc_tdls.o
endif
$(MODULE_NAME)-y += rust/rtw_debug_proc_fwps.o
$(MODULE_NAME)-y += rust/rtw_debug_proc_fw_offload.o
_rust_obj_rtw_debug_proc_smps :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_SUPPORT_STATIC_SMPS' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_obj_rtw_debug_proc_smps := y
endif
ifneq ($(filter -DCONFIG_SUPPORT_STATIC_SMPS,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_obj_rtw_debug_proc_smps := y
endif
ifneq ($(_rust_obj_rtw_debug_proc_smps),)
$(MODULE_NAME)-y += rust/rtw_debug_proc_smps.o
endif
$(MODULE_NAME)-y += rust/rtw_debug_proc_sreset.o
$(MODULE_NAME)-y += rust/rtw_debug_phy_cap.o
$(MODULE_NAME)-y += rust/rtw_debug_proc_phy_cap.o
$(MODULE_NAME)-y += rust/rtw_debug_proc_misc.o
$(MODULE_NAME)-y += rust/rtw_debug_proc_monitor.o
ifeq ($(CONFIG_80211W), y)
$(MODULE_NAME)-y += rust/rtw_debug_proc_tx_mgmt.o
endif
ifeq ($(CONFIG_BT_COEXIST), y)
$(MODULE_NAME)-y += rust/rtw_debug_proc_btcoex.o
endif
ifeq ($(CONFIG_MCC_MODE), y)
$(MODULE_NAME)-y += rust/rtw_debug_proc_mcc.o
endif
ifneq ($(_rust_cfg_ctrl_txss_by_tp),)
$(MODULE_NAME)-y += rust/rtw_debug_proc_txss.o
endif
ifneq ($(_rust_cfg_lps_chk_by_tp),)
$(MODULE_NAME)-y += rust/rtw_debug_proc_lps_tp.o
endif
$(MODULE_NAME)-y += rust/rtw_debug_proc_ack.o
ifneq ($(_rust_cfg_dbg_rf_cal),)
$(MODULE_NAME)-y += rust/rtw_debug_proc_cal.o
endif
ifeq ($(CONFIG_PCI_HCI), y)
$(MODULE_NAME)-y += rust/rtw_debug_proc_pci.o
$(MODULE_NAME)-y += rust/rtw_debug_proc_rings.o
endif
ifneq ($(_rust_cfg_prealloc_rx_skb_buffer),)
$(MODULE_NAME)-y += rust/rtw_debug_proc_rtkm.o
endif
ifneq ($(_rust_cfg_power_saving),)
$(MODULE_NAME)-y += rust/rtw_pwrctrl.o
$(MODULE_NAME)-y += rust/rtw_pwrctrl_ips.o
$(MODULE_NAME)-y += rust/rtw_pwrctrl_ps.o
$(MODULE_NAME)-y += rust/rtw_pwrctrl_lps_tp.o
$(MODULE_NAME)-y += rust/rtw_pwrctrl_lps_exec.o
$(MODULE_NAME)-y += rust/rtw_pwrctrl_rpwm.o
$(MODULE_NAME)-y += rust/rtw_pwrctrl_cpwm_int.o
$(MODULE_NAME)-y += rust/rtw_pwrctrl_alive.o
$(MODULE_NAME)-y += rust/rtw_pwrctrl_set_ps.o
endif
$(MODULE_NAME)-y += rust/rtw_pwrctrl_fw_ps.o
ifeq ($(CONFIG_WOWLAN), y)
$(MODULE_NAME)-y += rust/rtw_pwrctrl_wow.o
endif
ifeq ($(CONFIG_FWLPS_IN_IPS), y)
ccflags-y += -DCONFIG_FWLPS_IN_IPS
$(MODULE_NAME)-y += rust/rtw_pwrctrl_fw_ips.o
endif
ifneq ($(_rust_cfg_power_saving),)
$(MODULE_NAME)-y += rust/rtw_pwrctrl_ps_rdy.o
$(MODULE_NAME)-y += rust/rtw_pwrctrl_pm.o
endif
ifneq ($(_rust_cfg_power_saving),)
$(MODULE_NAME)-y += rust/rtw_pwrctrl_init.o
$(MODULE_NAME)-y += rust/rtw_pwrctrl_resume.o
$(MODULE_NAME)-y += rust/rtw_pwrctrl_wakeup.o
endif
$(MODULE_NAME)-y += rust/rtw_beamforming_cmd.o
$(MODULE_NAME)-y += rust/rtw_beamforming.o
$(MODULE_NAME)-y += rust/rtw_beamforming_sound.o
$(MODULE_NAME)-y += rust/rtw_mlme_rest.o
$(MODULE_NAME)-y += rust/rtw_mlme_ht_restructure.o
$(MODULE_NAME)-y += rust/rtw_mlme_80211d.o
$(MODULE_NAME)-y += rust/rtw_mlme_ext_rest.o
$(MODULE_NAME)-y += rust/rtw_mlme_ext_mgnt_attrib.o
$(MODULE_NAME)-y += rust/rtw_mlme_ext_peer_alive.o
$(MODULE_NAME)-y += rust/rtw_mlme_ext_scan.o
$(MODULE_NAME)-y += rust/rtw_mlme_ext_pick_ch.o
$(MODULE_NAME)-y += rust/rtw_mlme_ext_sitesurvey_cmd.o
$(MODULE_NAME)-y += rust/rtw_mlme_ext_band_ie.o
$(MODULE_NAME)-y += rust/rtw_cmd_rest.o
ifeq ($(CONFIG_WAPI_SUPPORT), y)
ccflags-y += -DCONFIG_RUST_WAPI_PN_CAM
$(MODULE_NAME)-$(CONFIG_WAPI_SUPPORT) += core/rtw_wapi_pn_cam_rust_acc.o \
					core/rtw_wapi_sms4_frame_rust_acc.o \
					rust/rtw_wapi.o
$(MODULE_NAME)-$(CONFIG_WAPI_SUPPORT) += rust/rtw_wapi_sms4.o
endif
ccflags-y += -DCONFIG_RUST_MI_NETIF_LEAF
rustflags-y += --cfg rust_mi_netif_leaf
ccflags-y += -DCONFIG_RUST_MI_DUMP_LEAF
rustflags-y += --cfg rust_mi_dump_leaf
ccflags-y += -DCONFIG_RUST_MI_SCAN_DRV_LEAF
rustflags-y += --cfg rust_mi_scan_drv_leaf
ccflags-y += -DCONFIG_RUST_MI_TIMER_INTF_LEAF
rustflags-y += --cfg rust_mi_timer_intf_leaf
$(MODULE_NAME)-y += rust/rtw_mi.o
ccflags-y += -DCONFIG_RUST_IOCTL_SET_LEAF
rustflags-y += --cfg rust_ioctl_set_leaf
$(MODULE_NAME)-y += rust/rtw_ioctl_set.o

# T21 (#1899): derive C-visible --cfg values from the effective preprocessor macro set.
RUST_GENERATED_CFGS := $(abspath $(src)/rust/generated_cfgs)
quiet_cmd_rust_generated_cfgs = RUSTCFG $(RUST_GENERATED_CFGS)
      cmd_rust_generated_cfgs = mkdir -p $(dir $(RUST_GENERATED_CFGS)) && $(src)/scripts/rust_cfgs.sh --out $(RUST_GENERATED_CFGS) --srcdir $(src) --cc $(CC) -- $(ccflags-y)

$(RUST_GENERATED_CFGS): $(src)/scripts/rust_cfgs.sh \
		$(src)/scripts/rust_cfgs.d/aliases.txt \
		$(src)/scripts/rust_cfgs.d/keep-case.txt FORCE
	$(call cmd,rust_generated_cfgs)

$(shell mkdir -p $(dir $(RUST_GENERATED_CFGS)) && \
	$(src)/scripts/rust_cfgs.sh --out $(RUST_GENERATED_CFGS) --srcdir $(src) --cc $(CC) -- $(ccflags-y))

# C-01: one rtw-core workspace crate (rust/crates/core) replaces the
# #[path]-duplicated rust/domain/types.rs. Kbuild units resolve it via
# --extern rtw_core=…; the codegen object carries the single linked copy.
RTW_CORE_DIR := rust-core
RTW_CORE_OBJ := $(obj)/$(RTW_CORE_DIR)/rtw_core_kbuild.o
RTW_CORE_RLIB := $(obj)/$(RTW_CORE_DIR)/librtw_core.rlib
rustflags-y += --extern rtw_core=$(RTW_CORE_RLIB)
$(MODULE_NAME)-y += $(RTW_CORE_DIR)/rtw_core_kbuild.o

# Kbuild-derived rustc flags for the core crate: the same base a module rust
# unit compiles with, minus rustflags-y cfgs/@files (the crate stays cfg-free
# by policy — see rust/crates/core/README.md). A content-stable stamp records
# the flag set (same pattern as the rust_cfgs.sh output): the rlib depends on
# the stamp, so a flag change (kernel config, RUSTFLAGS_MODULE, …) rebuilds
# the rlib/object exactly like kbuild rebuilds the rust units, while
# unchanged flags leave the stamp mtime — and the rlib — untouched.
RTW_CORE_KBUILD_RUSTFLAGS := $(KBUILD_RUSTFLAGS) $(KBUILD_RUSTFLAGS_MODULE) $(RUSTFLAGS_MODULE)
RTW_CORE_FLAGS_STAMP := $(obj)/$(RTW_CORE_DIR)/.rtw_core_flags

$(RTW_CORE_FLAGS_STAMP): FORCE
	$(Q)mkdir -p $(obj)/$(RTW_CORE_DIR)
	$(Q)printf '%s' 'RTW_CORE_KBUILD_RUSTFLAGS=$(RTW_CORE_KBUILD_RUSTFLAGS)' > $(obj)/$(RTW_CORE_DIR)/.flags.tmp; \
	if cmp -s $(obj)/$(RTW_CORE_DIR)/.flags.tmp $@; then \
		rm -f $(obj)/$(RTW_CORE_DIR)/.flags.tmp; \
	else \
		mv $(obj)/$(RTW_CORE_DIR)/.flags.tmp $@; \
	fi

$(RTW_CORE_RLIB): $(src)/rust/crates/core/src/lib.rs \
		$(src)/rust/crates/core/src/types.rs \
		$(src)/rust/crates/core/Cargo.toml \
		$(src)/scripts/rust-core-build.sh \
		$(RTW_CORE_FLAGS_STAMP)
	$(Q)RTW_CORE_KBUILD_RUSTFLAGS='$(RTW_CORE_KBUILD_RUSTFLAGS)' \
		$(src)/scripts/rust-core-build.sh --kernel --kdir "$(srctree)" \
		--out "$(obj)/$(RTW_CORE_DIR)" --emit rlib

$(RTW_CORE_OBJ): $(RTW_CORE_RLIB)
	$(Q)$(src)/scripts/rust-core-build.sh --kernel --kdir "$(srctree)" \
		--out "$(obj)/$(RTW_CORE_DIR)" --emit obj
	$(Q)printf 'cmd_rtw_core_kbuild.o := scripts/rust-core-build.sh (generated; no SYMVER CRCs)\n' \
		> $(obj)/$(RTW_CORE_DIR)/.rtw_core_kbuild.o.cmd

# Every rust Kbuild unit resolves --extern rtw_core=…, with a REAL (not
# order-only) prerequisite on the rlib so a single `make` rebuilds the rlib
# and its consumers together before the module link. The same loop carries the
# RUST_GENERATED_CFGS prerequisite (T21): a recipe-less `$(obj)/rust/%.o: …`
# pattern rule does not actually merge prerequisites in GNU make, so without
# this explicit prereq a cfg/macro change rebuilt C but left every rust unit
# stale (silent C/Rust cfg skew, reproducible via CONFIG_RTW_SW_LED). Safe now
# that rust_cfgs.sh rewrites the file only on content change. rtw_core_kbuild.o
# lives outside rust/ so the rust/%.o filter does not match itself.
$(foreach o,$(filter rust/%.o,$($(MODULE_NAME)-y)),$(eval $(obj)/$(o): $(RTW_CORE_RLIB) $(RUST_GENERATED_CFGS)))

# #2400 slice 1: the crypto primitives crate (rust/crates/crypto) — the first
# multi-crate workspace build. Same mechanics as rtw-core: one rlib the Kbuild
# units resolve via --extern, one extracted codegen object linked into the
# module. The crate itself is built with --dep rtw_core=… so its modules can
# use the shared domain types; it stays cfg-free (host_crypto_test/target_endian
# only), so it needs no generated kernel cfgs yet.
RTW_CRYPTO_DIR := rust-crypto
RTW_CRYPTO_OBJ := $(obj)/$(RTW_CRYPTO_DIR)/rtw_crypto_kbuild.o
RTW_CRYPTO_RLIB := $(obj)/$(RTW_CRYPTO_DIR)/librtw_crypto.rlib
$(MODULE_NAME)-y += $(RTW_CRYPTO_DIR)/rtw_crypto_kbuild.o

RTW_CRYPTO_KBUILD_RUSTFLAGS := $(KBUILD_RUSTFLAGS) $(KBUILD_RUSTFLAGS_MODULE) $(RUSTFLAGS_MODULE)
RTW_CRYPTO_FLAGS_STAMP := $(obj)/$(RTW_CRYPTO_DIR)/.rtw_crypto_flags

$(RTW_CRYPTO_FLAGS_STAMP): FORCE
	$(Q)mkdir -p $(obj)/$(RTW_CRYPTO_DIR)
	$(Q)printf '%s' 'RTW_CRYPTO_KBUILD_RUSTFLAGS=$(RTW_CRYPTO_KBUILD_RUSTFLAGS)' > $(obj)/$(RTW_CRYPTO_DIR)/.flags.tmp; \
	if cmp -s $(obj)/$(RTW_CRYPTO_DIR)/.flags.tmp $@; then \
		rm -f $(obj)/$(RTW_CRYPTO_DIR)/.flags.tmp; \
	else \
		mv $(obj)/$(RTW_CRYPTO_DIR)/.flags.tmp $@; \
	fi

# Every crate source (and the bindgen output its units include) must be a
# prerequisite so an edit to any moved unit rebuilds the rlib/object/module,
# matching the rtw-core rule that lists types.rs.
RTW_CRYPTO_SRC_DEPS := $(wildcard $(src)/rust/crates/crypto/src/*.rs)

$(RTW_CRYPTO_RLIB): $(src)/rust/crates/crypto/src/lib.rs \
		$(RTW_CRYPTO_SRC_DEPS) \
		$(src)/rust/crates/crypto/Cargo.toml \
		$(src)/rust/bindings/generated.rs \
		$(src)/scripts/rust-core-build.sh \
		$(RTW_CORE_RLIB) \
		$(RTW_CRYPTO_FLAGS_STAMP)
	$(Q)RTW_CRYPTO_KBUILD_RUSTFLAGS='$(RTW_CRYPTO_KBUILD_RUSTFLAGS)' \
		$(src)/scripts/rust-core-build.sh --kernel --kdir "$(srctree)" \
		--out "$(obj)/$(RTW_CRYPTO_DIR)" --emit rlib \
		--crate rtw_crypto --dep rtw_core=$(RTW_CORE_RLIB)

$(RTW_CRYPTO_OBJ): $(RTW_CRYPTO_RLIB)
	$(Q)$(src)/scripts/rust-core-build.sh --kernel --kdir "$(srctree)" \
		--out "$(obj)/$(RTW_CRYPTO_DIR)" --emit obj \
		--crate rtw_crypto
	$(Q)printf 'cmd_rtw_crypto_kbuild.o := scripts/rust-core-build.sh (generated; no SYMVER CRCs)\n' \
		> $(obj)/$(RTW_CRYPTO_DIR)/.rtw_crypto_kbuild.o.cmd

rustflags-y += @$(RUST_GENERATED_CFGS)
endif

obj-$(CONFIG_RTL8822BU) := $(MODULE_NAME).o

else

export CONFIG_RTL8822BU = m

# RfL out-of-tree contract: KDIR overrides platform KSRC when set
# (make KDIR=/path/to/rust-enabled-kernel LLVM=1).
ifneq ($(KDIR),)
KSRC := $(KDIR)
endif

KBUILD_OPTS := ARCH=$(ARCH) CROSS_COMPILE=$(CROSS_COMPILE)
ifneq ($(LLVM),)
KBUILD_OPTS += LLVM=$(LLVM)
endif

all: modules

migration-progress:
	@./scripts/ci/compute-migration-progress.sh

# L1 ABI gate (T1): compare global symbols in OLD.o vs NEW.o after a C→Rust swap.
# Example (W1-03 aes-ctr pilot):
#   make rust-check-symbols OLD=/tmp/aes-ctr-c.o NEW=rust/aes_ctr.o
RUST_CHECK_NM ?= $(if $(filter 1,$(LLVM)),llvm-nm,nm)

.PHONY: rust-check-symbols rust-check-symbols-selftest rust-check-symbols-aes-internal rust-check-symbols-aes-internal-part1 rust-check-symbols-aes-internal-part2 rust-check-symbols-aes-internal-part3 rust-objects-aes-ctr rust-objects-aes-omac1 rust-objects-gcmp rust-objects-aes-siv rust-objects-aes-ccm rust-objects-aes-gcm rust-objects-aes-gcm-c rust-objects-ccmp rust-objects-ccmp-c rust-objects-aes-internal rust-objects-aes-internal-c rust-objects-aes-internal-enc rust-objects-aes-internal-enc-c rust-objects-sha256 rust-objects-sha256-c rust-objects-sha256-prf rust-objects-rtw-crypto-wrap rust-objects-rtw-crypto-wrap-c rust-objects-rtw-chplan rust-objects-rtw-chplan-c rust-check-symbols-rtw-chplan rust-objects-rtw-swcrypto rust-objects-rtw-swcrypto-c rust-check-symbols-rtw-swcrypto rust-objects-rtw-ieee80211 rust-objects-rtw-ieee80211-c rust-check-symbols-rtw-ieee80211 rust-objects-rtw-security rust-objects-rtw-security-c rust-check-symbols-rtw-security rust-objects-rtw-security-rest rust-objects-rtw-security-rest-misc-c rust-check-symbols-rtw-security-rest-misc rust-objects-rtw-wlan-util rust-objects-rtw-wlan-util-c rust-check-symbols-rtw-wlan-util
rust-check-symbols:
	@test -n "$(OLD)" && test -n "$(NEW)" || { \
		echo "Usage: make rust-check-symbols OLD=path/to/old.o NEW=path/to/new.o [ALLOWLIST=path.allow] [ALLOW_VACUOUS=1]"; \
		exit 1; }
	NM=$(RUST_CHECK_NM) ./docs/rust-migration/scripts/check-symbols.sh "$(OLD)" "$(NEW)" \
		$(if $(ALLOWLIST),--allowlist "$(ALLOWLIST)",) \
		$(if $(ALLOW_VACUOUS),--allow-vacuous,)

rust-objects-aes-ctr:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-aes-ctr"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/aes_ctr.o

rust-objects-aes-omac1:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-aes-omac1"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/aes_omac1.o

rust-objects-gcmp:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-gcmp"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/gcmp.o

rust-objects-aes-siv:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-aes-siv"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/aes_siv.o

rust-objects-aes-ccm:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-aes-ccm"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/aes_ccm.o

rust-objects-aes-gcm:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-aes-gcm"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/aes_gcm.o

# L1 OLD reference for aes_gcm_ae swap (C TU still in-tree for W2-07 oracle until W2-08).
rust-objects-aes-gcm-c:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-aes-gcm-c"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) core/crypto/aes-gcm.o

rust-objects-ccmp:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-ccmp"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/ccmp.o

# L1 OLD reference for full ccmp swap (C TU still in-tree for host oracle).
rust-objects-ccmp-c:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-ccmp-c"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) core/crypto/ccmp.o

rust-objects-aes-internal:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-aes-internal"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/aes_internal.o

# L1 OLD reference for full aes-internal swap (C TU still in-tree for host oracle).
rust-objects-aes-internal-c:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-aes-internal-c"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) core/crypto/aes-internal.o

# W2-14 L1: full aes-internal.c swap (no allowlist).
rust-check-symbols-aes-internal: rust-objects-aes-internal-c rust-objects-aes-internal
	$(MAKE) rust-check-symbols OLD=core/crypto/aes-internal.o NEW=rust/aes_internal.o

# W2-11 part 1 L1 (historical): Te0 moved to rust/aes_internal.o.
rust-check-symbols-aes-internal-part1: rust-objects-aes-internal-c rust-objects-aes-internal
	$(MAKE) rust-check-symbols OLD=core/crypto/aes-internal.o NEW=rust/aes_internal.o \
		ALLOWLIST=docs/rust-migration/scripts/aes_internal_part1.allow

# W2-12 part 2 L1 (historical): Te0+Td0 in rust/aes_internal.o.
rust-check-symbols-aes-internal-part2: rust-objects-aes-internal-c rust-objects-aes-internal
	$(MAKE) rust-check-symbols OLD=core/crypto/aes-internal.o NEW=rust/aes_internal.o \
		ALLOWLIST=docs/rust-migration/scripts/aes_internal_part2.allow

# W2-13 part 3 L1 (historical): Te0+Td0+Td4s+rcons in rust/aes_internal.o.
rust-check-symbols-aes-internal-part3: rust-objects-aes-internal-c rust-objects-aes-internal
	$(MAKE) rust-check-symbols OLD=core/crypto/aes-internal.o NEW=rust/aes_internal.o \
		ALLOWLIST=docs/rust-migration/scripts/aes_internal_part3.allow

rust-objects-aes-internal-enc:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-aes-internal-enc"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/aes_internal_enc.o

rust-objects-aes-internal-enc-c:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-aes-internal-enc-c"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) core/crypto/aes-internal-enc.o

# rust-objects-sha256-internal retired (#2400 slice 1): the unit moved into the
# rtw-crypto workspace crate; its codegen object is $(RTW_CRYPTO_OBJ).

rust-objects-sha256:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-sha256"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/sha256.o

# L1 OLD reference for sha256.c swap (C TU no longer in rtk_core).
rust-objects-sha256-c:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-sha256-c"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) core/crypto/sha256.o

rust-objects-sha256-prf:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-sha256-prf"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/sha256_prf.o

rust-objects-rtw-crypto-wrap:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-rtw-crypto-wrap"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_crypto_wrap.o

# L1 OLD reference for rtw_crypto_wrap swap (C TU no longer in rtk_core).
rust-objects-rtw-crypto-wrap-c:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-rtw-crypto-wrap-c"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) core/crypto/rtw_crypto_wrap.o

# L1 helpers for rtw_chplan lookup swap (W2-17b).
rust-objects-rtw-chplan:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-rtw-chplan"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_chplan.o

rust-objects-rtw-chplan-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_CHPLAN_TEST -o core/rtw_chplan_c_ref.o core/rtw_chplan.c

rust-check-symbols-rtw-chplan: rust-objects-rtw-chplan-c rust-objects-rtw-chplan
	@$(RUST_CHECK_NM) rust/rtw_chplan.o | grep -q ' U rtw_chdef_5g_len' || { \
		echo "rust/rtw_chplan.o missing rtw_chdef_5g_len — ieee80211_band_5ghz cfg not applied?"; \
		exit 1; }
	$(MAKE) rust-check-symbols OLD=core/rtw_chplan_c_ref.o NEW=rust/rtw_chplan.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_chplan_lookup.allow
	$(MAKE) rust-check-symbols OLD=core/rtw_chplan_c_ref.o NEW=rust/rtw_chplan.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_chplan_init.allow

# W3-17: compare pre-port core/rtw_chplan_rest.o against rust/rtw_chplan_rest.o.
rust-objects-rtw-chplan-rest:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-rtw-chplan-rest"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_chplan_rest.o

rust-objects-rtw-chplan-rest-c:
	@set -e; \
	backup=$$(mktemp); \
	trap 'mv "$$backup" core/rtw_chplan_rest.c; rm -f core/rtw_chplan_rest.o' EXIT; \
	cp core/rtw_chplan_rest.c "$$backup"; \
	git -c safe.directory=* show origin/master:core/rtw_chplan_rest.c > core/rtw_chplan_rest.c; \
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) core/rtw_chplan_rest.o; \
	cp core/rtw_chplan_rest.o tests/host/chplan/chplan_rest_c_ref.o; \
	mv "$$backup" core/rtw_chplan_rest.c; \
	rm -f core/rtw_chplan_rest.o; \
	trap - EXIT

rust-check-symbols-rtw-chplan-rest: rust-objects-rtw-chplan-rest-c rust-objects-rtw-chplan-rest
	$(MAKE) rust-check-symbols OLD=tests/host/chplan/chplan_rest_c_ref.o NEW=rust/rtw_chplan_rest.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_chplan_rest.allow ALLOW_VACUOUS=1

# W3-18: compare pre-port core/rtw_io_rest.o against rust/rtw_io_rest.o.
rust-objects-rtw-io-rest:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-rtw-io-rest"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_io_rest.o

rust-objects-rtw-io-rest-c:
	@set -e; \
	backup=$$(mktemp); \
	trap 'mv "$$backup" core/rtw_io_rest.c; rm -f core/rtw_io_rest.o' EXIT; \
	cp core/rtw_io_rest.c "$$backup"; \
	git -c safe.directory=* show origin/master:core/rtw_io_rest.c > core/rtw_io_rest.c; \
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) core/rtw_io_rest.o; \
	cp core/rtw_io_rest.o tests/host/io/io_rest_c_ref.o; \
	mv "$$backup" core/rtw_io_rest.c; \
	rm -f core/rtw_io_rest.o; \
	trap - EXIT

rust-check-symbols-rtw-io-rest: rust-objects-rtw-io-rest-c rust-objects-rtw-io-rest
	$(MAKE) rust-check-symbols OLD=tests/host/io/io_rest_c_ref.o NEW=rust/rtw_io_rest.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_io_rest.allow ALLOW_VACUOUS=1

# W3-125 PR3/PR8: scan_mode, setband, regd, bssid_list_scan leaf setters — C ref vs rust/rtw_ioctl_set.o.
rust-objects-rtw-ioctl-set:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-rtw-ioctl-set"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_ioctl_set.o

rust-objects-rtw-ioctl-set-c:
	gcc -c -Wall -Wextra -Werror -O2 -DCONFIG_RTW_IOCTL_SET_COUNTRY \
		-o tests/host/ioctl_set/ioctl_set_scan_band_c_ref.o \
		tests/host/ioctl_set/ioctl_set_scan_band_c_ref.c

rust-check-symbols-rtw-ioctl-set: rust-objects-rtw-ioctl-set-c rust-objects-rtw-ioctl-set
	$(MAKE) rust-check-symbols OLD=tests/host/ioctl_set/ioctl_set_scan_band_c_ref.o NEW=rust/rtw_ioctl_set.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_ioctl_set.allow ALLOW_VACUOUS=1

# W3-19: compare pre-port core/rtw_rf_rest.o against rust/rtw_rf_rest.o.
rust-objects-rtw-rf-rest:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-rtw-rf-rest"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_rf_rest.o

rust-objects-rtw-rf-rest-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -Wno-format-truncation -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_RF_TEST -o tests/host/rf/rf_rest_c_ref.o core/rtw_rf_rest.c

rust-check-symbols-rtw-rf-rest: rust-objects-rtw-rf-rest-c rust-objects-rtw-rf-rest
	$(MAKE) rust-check-symbols OLD=tests/host/rf/rf_rest_c_ref.o NEW=rust/rtw_rf_rest.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_rf_rest.allow

rust-objects-rtw-swcrypto:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-rtw-swcrypto"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_swcrypto.o

rust-objects-rtw-swcrypto-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core/crypto \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_CRYPTO_TEST -DHOST_SWCRYPTO_TEST -DHOST_SWCRYPTO_WRAPPER_ONLY \
		-o core/rtw_swcrypto_c_ref.o core/rtw_swcrypto.c

rust-check-symbols-rtw-swcrypto: rust-objects-rtw-swcrypto-c rust-objects-rtw-swcrypto
	$(MAKE) rust-check-symbols OLD=core/rtw_swcrypto_c_ref.o NEW=rust/rtw_swcrypto.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_swcrypto_wrappers.allow

rust-objects-rtw-ieee80211:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-rtw-ieee80211"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_ieee80211.o

rust-objects-rtw-ieee80211-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/ie/ie_c_ref.o tests/host/ie/ie_c_oracle.c

rust-check-symbols-rtw-ieee80211: rust-objects-rtw-ieee80211-c rust-objects-rtw-ieee80211
	$(MAKE) rust-check-symbols OLD=tests/host/ie/ie_c_ref.o NEW=rust/rtw_ieee80211.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_ieee80211.allow

# W3-26: compare pre-port core/rtw_ieee80211_rest.o against rust/rtw_ieee80211_rest.o.
rust-objects-rtw-ieee80211-rest:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-rtw-ieee80211-rest"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_ieee80211_rest.o

rust-objects-rtw-ieee80211-rest-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/include \
		-I$(shell pwd)/tests/host/wlan_util \
		-DHOST_IEEE80211_REST_TEST -DHOST_IEEE80211_REST_RATE_SECTION_TEST \
		-DHOST_IEEE80211_REST_HT_MCS_AMSDU_TEST \
		-DHOST_IEEE80211_REST_P2P_IE_TEST \
		-DHOST_IEEE80211_REST_WFD_MULTIAP_TEST -DCONFIG_WFD -DCONFIG_RTW_MULTI_AP \
		-o tests/host/ie/ie_rest_c_ref.o core/rtw_ieee80211_rest.c

rust-check-symbols-rtw-ieee80211-rest: rust-objects-rtw-ieee80211-rest-c rust-objects-rtw-ieee80211-rest
	$(MAKE) rust-check-symbols OLD=tests/host/ie/ie_rest_c_ref.o NEW=rust/rtw_ieee80211_rest.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_ieee80211_rest.allow

rust-objects-rtw-security:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-rtw-security"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_security.o

rust-objects-rtw-security-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/security/security_type_c_ref.o tests/host/security/security_type_c_oracle.c

rust-check-symbols-rtw-security: rust-objects-rtw-security-c rust-objects-rtw-security
	$(MAKE) rust-check-symbols OLD=tests/host/security/security_type_c_ref.o NEW=rust/rtw_security.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_security_type_str.allow

# W3-15 misc slice: compare pre-port core/rtw_security_rest.o (frozen at adf5beb)
# against rust/rtw_security_rest.o.
SECURITY_REST_MISC_C_REF_COMMIT ?= adf5beb

rust-objects-rtw-security-rest:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-rtw-security-rest"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_security_rest.o

rust-objects-rtw-security-rest-misc-c:
	@set -e; \
	ref_commit="$(SECURITY_REST_MISC_C_REF_COMMIT)"; \
	backup=$$(mktemp); \
	trap 'mv "$$backup" core/rtw_security_rest.c; rm -f core/rtw_security_rest.o' EXIT; \
	cp core/rtw_security_rest.c "$$backup"; \
	git -c safe.directory=* show "$$ref_commit:core/rtw_security_rest.c" > core/rtw_security_rest.c; \
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) core/rtw_security_rest.o; \
	cp core/rtw_security_rest.o tests/host/security/security_rest_misc_c_ref.o; \
	mv "$$backup" core/rtw_security_rest.c; \
	rm -f core/rtw_security_rest.o; \
	trap - EXIT

rust-check-symbols-rtw-security-rest-misc: rust-objects-rtw-security-rest-misc-c rust-objects-rtw-security-rest
	$(MAKE) rust-check-symbols OLD=tests/host/security/security_rest_misc_c_ref.o NEW=rust/rtw_security_rest.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_security_rest_misc.allow

rust-objects-rtw-wlan-util:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-rtw-wlan-util"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_wlan_util.o

rust-objects-rtw-wlan-util-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-I$(shell pwd)/tests/host/wlan_util \
		-o tests/host/wlan_util/wlan_util_rate_c_ref.o tests/host/wlan_util/wlan_util_c_oracle.c

rust-check-symbols-rtw-wlan-util: rust-objects-rtw-wlan-util-c rust-objects-rtw-wlan-util
	$(MAKE) rust-check-symbols OLD=tests/host/wlan_util/wlan_util_rate_c_ref.o NEW=rust/rtw_wlan_util.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_wlan_util_rate.allow

# W3-135: SMS4 block core in rust/rtw_wapi_sms4.rs vs core/rtw_wapi_sms4.c.
rust-objects-rtw-wapi-sms4:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-rtw-wapi-sms4"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_wapi_sms4.o

rust-objects-rtw-wapi-sms4-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -DWAPI_SMS4_L1_REF \
		-o tests/host/wapi_sms4/wapi_sms4_core_c_ref.o tests/host/wapi_sms4/wapi_sms4_c_oracle.c

rust-objects-rtw-wapi-sms4-pn-iv-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -DWAPI_PN_IV_L1_REF \
		-o tests/host/wapi_sms4/wapi_sms4_pn_iv_c_ref.o tests/host/wapi_sms4/wapi_sms4_pn_iv_c_oracle.c

rust-objects-rtw-wapi-sms4-ofb-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/tests/host/wapi_sms4 \
		-DWAPI_SMS4_OFB_L1_REF \
		-o tests/host/wapi_sms4/wapi_sms4_ofb_c_ref.ofb.o \
		tests/host/wapi_sms4/wapi_sms4_ofb_c_oracle.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -DWAPI_SMS4_L1_REF \
		-o tests/host/wapi_sms4/wapi_sms4_ofb_c_ref.core.o \
		tests/host/wapi_sms4/wapi_sms4_c_oracle.c
	ld -r -o tests/host/wapi_sms4/wapi_sms4_ofb_c_ref.o \
		tests/host/wapi_sms4/wapi_sms4_ofb_c_ref.ofb.o \
		tests/host/wapi_sms4/wapi_sms4_ofb_c_ref.core.o

rust-objects-rtw-wapi-sms4-mic-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/tests/host/wapi_sms4 \
		-DWAPI_SMS4_MIC_L1_REF \
		-o tests/host/wapi_sms4/wapi_sms4_mic_c_ref.mic.o \
		tests/host/wapi_sms4/wapi_sms4_mic_c_oracle.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -DWAPI_SMS4_L1_REF \
		-o tests/host/wapi_sms4/wapi_sms4_mic_c_ref.core.o \
		tests/host/wapi_sms4/wapi_sms4_c_oracle.c
	ld -r -o tests/host/wapi_sms4/wapi_sms4_mic_c_ref.o \
		tests/host/wapi_sms4/wapi_sms4_mic_c_ref.mic.o \
		tests/host/wapi_sms4/wapi_sms4_mic_c_ref.core.o

rust-objects-rtw-wapi-sms4-qos-pn-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/wapi_sms4 -DWAPI_SMS4_QOS_PN_L1_REF \
		-o tests/host/wapi_sms4/wapi_sms4_qos_pn_c_ref.o \
		tests/host/wapi_sms4/wapi_sms4_qos_pn_c_oracle.c

rust-objects-rtw-wapi-sms4-frame-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/wapi_sms4 -I$(shell pwd)/tests/host/include \
		-DWAPI_SMS4_FRAME_L1_REF \
		-o tests/host/wapi_sms4/wapi_sms4_frame_c_ref.o \
		tests/host/wapi_sms4/wapi_sms4_frame_c_oracle.c

rust-check-symbols-rtw-wapi-sms4: rust-objects-rtw-wapi-sms4-c rust-objects-rtw-wapi-sms4-pn-iv-c rust-objects-rtw-wapi-sms4-ofb-c rust-objects-rtw-wapi-sms4-mic-c rust-objects-rtw-wapi-sms4-qos-pn-c rust-objects-rtw-wapi-sms4-frame-c rust-objects-rtw-wapi-sms4
	$(MAKE) rust-check-symbols OLD=tests/host/wapi_sms4/wapi_sms4_core_c_ref.o NEW=rust/rtw_wapi_sms4.o
	$(MAKE) rust-check-symbols OLD=tests/host/wapi_sms4/wapi_sms4_pn_iv_c_ref.o NEW=rust/rtw_wapi_sms4.o ALLOW_VACUOUS=1
	$(MAKE) rust-check-symbols OLD=tests/host/wapi_sms4/wapi_sms4_ofb_c_ref.o NEW=rust/rtw_wapi_sms4.o ALLOW_VACUOUS=1
	$(MAKE) rust-check-symbols OLD=tests/host/wapi_sms4/wapi_sms4_mic_c_ref.o NEW=rust/rtw_wapi_sms4.o ALLOW_VACUOUS=1
	$(MAKE) rust-check-symbols OLD=tests/host/wapi_sms4/wapi_sms4_qos_pn_c_ref.o NEW=rust/rtw_wapi_sms4.o ALLOW_VACUOUS=1
	$(MAKE) rust-check-symbols OLD=tests/host/wapi_sms4/wapi_sms4_frame_c_ref.o NEW=rust/rtw_wapi_sms4.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_wapi_sms4_frame.allow ALLOW_VACUOUS=1

# W3-33/W3-34: compare host C oracle (rtw_rm_util_rest.c) against host Rust oracle.
rust-objects-rtw-rm-util-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_RM_TEST -DCONFIG_RTW_80211K \
		-o tests/host/rm/rm_rest_c_ref.o core/rtw_rm_util_rest.c

rust-objects-rtw-rm-util-rust-ref:
	rustc -C opt-level=2 -C overflow-checks=on --cfg host_rm_test \
		--emit=obj=tests/host/rm/rm_rest_rust_ref.o \
		--crate-type lib rust/rtw_rm_util.rs

rust-check-symbols-rtw-rm-util: rust-objects-rtw-rm-util-c rust-objects-rtw-rm-util-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/rm/rm_rest_c_ref.o NEW=tests/host/rm/rm_rest_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_rm_util.allow

# W3-35: compare host C oracle (rtw_vht_rest.c) against host Rust oracle.
rust-objects-rtw-vht-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_VHT_TEST -DROKU_PRIVATE \
		-o tests/host/vht/vht_rest_c_ref.o core/rtw_vht_rest.c

rust-objects-rtw-vht-rust-ref:
	rustc -C opt-level=2 -C overflow-checks=on --cfg host_vht_test \
		--emit=obj=tests/host/vht/vht_rest_rust_ref.o \
		--crate-type lib rust/rtw_vht.rs

rust-check-symbols-rtw-vht: rust-objects-rtw-vht-c rust-objects-rtw-vht-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/vht/vht_rest_c_ref.o NEW=tests/host/vht/vht_rest_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_vht.allow

# W3-36 PR4: compare host C oracle for rtw_restructure_vht_ie against Rust kernel export.
rust-objects-rtw-vht-restructure-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_VHT_RESTRUCTURE_TEST \
		-o tests/host/vht/vht_restructure_c_ref.o core/rtw_vht_rest.c

rust-objects-rtw-vht-restructure-rust-ref:
	rustc -C opt-level=2 -C overflow-checks=on --cfg host_vht_restructure_test \
		--emit=obj=tests/host/vht/vht_restructure_rust_ref.o \
		--crate-type lib rust/rtw_vht.rs

rust-check-symbols-rtw-vht-restructure: rust-objects-rtw-vht-restructure-c rust-objects-rtw-vht-restructure-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/vht/vht_restructure_c_ref.o NEW=tests/host/vht/vht_restructure_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_vht_restructure.allow

# W3-45: compare host C oracle for VHT MCS/rate helpers against Rust export.
rust-objects-rtw-vht-mcs-rate-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_VHT_MCS_RATE_TEST \
		-o tests/host/vht/vht_mcs_rate_c_ref.o tests/host/vht/vht_mcs_rate_c_oracle.c

rust-objects-rtw-vht-mcs-rate-rust-ref:
	rustc -C opt-level=2 -C overflow-checks=on --cfg host_vht_mcs_rate_test \
		--emit=obj=tests/host/vht/vht_mcs_rate_rust_ref.o \
		--crate-type lib rust/rtw_vht.rs

rust-check-symbols-rtw-vht-mcs-rate: rust-objects-rtw-vht-mcs-rate-c rust-objects-rtw-vht-mcs-rate-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/vht/vht_mcs_rate_c_ref.o NEW=tests/host/vht/vht_mcs_rate_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_vht_mcs_rate.allow

# W3-84 PR8: host C cap/operation IE vs kernel Rust.
rust-objects-rtw-vht-build-cap-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_VHT_BUILD_TEST \
		-o tests/host/vht/vht_build_cap_c_ref.o core/rtw_vht_build.c

rust-objects-rtw-vht-build-cap-kern:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-vht-build-cap-kern"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_vht_build_kern.o
rust-check-symbols-rtw-vht-build-cap: rust-objects-rtw-vht-build-cap-c rust-objects-rtw-vht-build-cap-kern
	$(MAKE) rust-check-symbols OLD=tests/host/vht/vht_build_cap_c_ref.o NEW=rust/rtw_vht_build_kern.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_vht_build.allow ALLOW_VACUOUS=1

# W3-37: compare host C oracle (rtw_sta_mgt_rest.c) against host Rust oracle.
rust-objects-rtw-sta-mgt-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_STA_MGT_TEST -DCONFIG_RTW_MACADDR_ACL -DCONFIG_RTW_PRE_LINK_STA \
		-o tests/host/sta_mgt/sta_mgt_rest_c_ref.o core/rtw_sta_mgt_rest.c

rust-objects-rtw-sta-mgt-rust-ref:
	rustc -C opt-level=2 -C overflow-checks=on --cfg host_sta_mgt_test \
		--emit=obj=tests/host/sta_mgt/sta_mgt_rest_rust_ref.o \
		--crate-type lib rust/rtw_sta_mgt.rs

rust-objects-rtw-sta-mgt-aid-rust-ref:
	rustc -C opt-level=2 -C overflow-checks=on --cfg host_sta_mgt_test \
		--emit=obj=tests/host/sta_mgt/sta_mgt_aid_rust_ref.o \
		--crate-type lib rust/rtw_sta_mgt_aid.rs

rust-check-symbols-rtw-sta-mgt: rust-objects-rtw-sta-mgt-c rust-objects-rtw-sta-mgt-rust-ref rust-objects-rtw-sta-mgt-aid-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/sta_mgt/sta_mgt_rest_c_ref.o NEW=tests/host/sta_mgt/sta_mgt_rest_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_sta_mgt.allow
	$(MAKE) rust-check-symbols OLD=tests/host/sta_mgt/sta_mgt_rest_c_ref.o NEW=tests/host/sta_mgt/sta_mgt_aid_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_sta_mgt_aid.allow

# W3-38 PR5/PR6: aid-only L1 (CI l1-targets invokes this separately from ACL check).
rust-check-symbols-rtw-sta-mgt-aid: rust-objects-rtw-sta-mgt-c rust-objects-rtw-sta-mgt-aid-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/sta_mgt/sta_mgt_rest_c_ref.o NEW=tests/host/sta_mgt/sta_mgt_aid_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_sta_mgt_aid.allow

# W3-55 PR3: stctl-only L1 (host C oracle vs host Rust oracle).
rust-objects-rtw-sta-mgt-stctl-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_STA_MGT_TEST -o tests/host/sta_mgt/sta_mgt_stctl_c_ref.o core/rtw_sta_mgt_stctl.c

rust-objects-rtw-sta-mgt-stctl-rust-ref:
	rustc -C opt-level=2 -C overflow-checks=on --cfg host_sta_mgt_test \
		--emit=obj=tests/host/sta_mgt/sta_mgt_stctl_rust_ref.o \
		--crate-type lib rust/rtw_sta_mgt_stctl.rs

rust-check-symbols-rtw-sta-mgt-stctl: rust-objects-rtw-sta-mgt-stctl-c rust-objects-rtw-sta-mgt-stctl-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/sta_mgt/sta_mgt_stctl_c_ref.o NEW=tests/host/sta_mgt/sta_mgt_stctl_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_sta_mgt_stctl.allow

# W3-77 PR6: lookup-only L1 (host C oracle vs host Rust oracle).
rust-objects-rtw-sta-mgt-lookup-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_STA_MGT_TEST -o tests/host/sta_mgt/sta_mgt_lookup_c_ref.o core/rtw_sta_mgt_lookup.c

rust-objects-rtw-sta-mgt-lookup-rust-ref:
	rustc -C opt-level=2 -C overflow-checks=on --cfg host_sta_mgt_test \
		--emit=obj=tests/host/sta_mgt/sta_mgt_lookup_rust_ref.o \
		--crate-type lib rust/rtw_sta_mgt_lookup.rs

rust-check-symbols-rtw-sta-mgt-lookup: rust-objects-rtw-sta-mgt-lookup-c rust-objects-rtw-sta-mgt-lookup-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/sta_mgt/sta_mgt_lookup_c_ref.o NEW=tests/host/sta_mgt/sta_mgt_lookup_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_sta_mgt_lookup.allow

# W3-55 PR3: ap_rest-only L1 (host C oracle vs host Rust oracle).
rust-objects-rtw-ap-rest-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_AP_REST_TEST -DCONFIG_FW_HANDLE_TXBCN -DCONFIG_LIMITED_AP_NUM=4 \
		-o tests/host/ap/ap_rest_c_ref.o core/rtw_ap_rest.c

rust-objects-rtw-ap-rest-rust-ref:
	rustc -C opt-level=2 -C overflow-checks=on --cfg host_ap_rest_test --cfg fw_handle_txbcn \
		--emit=obj=tests/host/ap/ap_rest_rust_ref.o \
		--crate-type lib rust/rtw_ap_rest.rs

rust-check-symbols-rtw-ap-rest: rust-objects-rtw-ap-rest-c rust-objects-rtw-ap-rest-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/ap/ap_rest_c_ref.o NEW=tests/host/ap/ap_rest_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_ap_rest.allow

# W3-82 PR3: chk_sta_is_alive L1 (host C vs host Rust oracle).
rust-objects-rtw-ap-sta-alive-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_AP_STA_ALIVE_TEST \
		-o tests/host/ap/ap_sta_alive_c_ref.o core/rtw_ap_sta_alive.c

rust-objects-rtw-ap-sta-alive-rust-ref:
	rustc --edition 2021 -C opt-level=2 -C overflow-checks=on --cfg host_ap_sta_alive_test \
		--emit=obj=tests/host/ap/ap_sta_alive_rust_ref.o \
		--crate-type lib rust/rtw_ap_sta_alive.rs

rust-check-symbols-rtw-ap-sta-alive: rust-objects-rtw-ap-sta-alive-c rust-objects-rtw-ap-sta-alive-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/ap/ap_sta_alive_c_ref.o NEW=tests/host/ap/ap_sta_alive_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_ap_sta_alive.allow

# W3-83 PR3: rtw_ap_update_sta_ra_info L1 (host C vs host Rust oracle).
rust-objects-rtw-ap-sta-ra-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_AP_STA_RA_TEST \
		-o tests/host/ap/ap_sta_ra_c_ref.o core/rtw_ap_sta_ra.c

rust-objects-rtw-ap-sta-ra-rust-ref:
	rustc --edition 2021 -C opt-level=2 -C overflow-checks=on --cfg host_ap_sta_ra_test \
		--emit=obj=tests/host/ap/ap_sta_ra_rust_ref.o \
		--crate-type lib rust/rtw_ap_sta_ra.rs

rust-check-symbols-rtw-ap-sta-ra: rust-objects-rtw-ap-sta-ra-c rust-objects-rtw-ap-sta-ra-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/ap/ap_sta_ra_c_ref.o NEW=tests/host/ap/ap_sta_ra_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_ap_sta_ra.allow

# W3-81 PR3: beacon HT/WPS/ERP kernel object L1 (host C ref vs kbuild Rust object).
rust-objects-rtw-ap-bcn-update-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_AP_BCN_UPDATE_TEST \
		-o tests/host/ap/ap_bcn_update_c_ref.o core/rtw_ap_bcn_update.c

rust-objects-rtw-ap-bcn-update-kern:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-ap-bcn-update-kern"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_ap_bcn_update_kern.o

rust-check-symbols-rtw-ap-bcn-update: rust-objects-rtw-ap-bcn-update-c rust-objects-rtw-ap-bcn-update-kern
	$(MAKE) rust-check-symbols OLD=tests/host/ap/ap_bcn_update_c_ref.o NEW=rust/rtw_ap_bcn_update_kern.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_ap_bcn_update.allow

# W3-75 follow-up (#830): beacon IE add/remove L1 (host C ref vs kbuild Rust object).
rust-objects-rtw-ap-bcn-ie-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-sign-compare -Wno-pointer-sign -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_AP_BCN_IE_TEST \
		-o tests/host/ap/ap_bcn_ie_c_ref.o core/rtw_ap_bcn_ie.c

rust-objects-rtw-ap-bcn-ie:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-ap-bcn-ie"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_ap_bcn_ie.o

rust-check-symbols-rtw-ap-bcn-ie: rust-objects-rtw-ap-bcn-ie-c rust-objects-rtw-ap-bcn-ie
	$(MAKE) rust-check-symbols OLD=tests/host/ap/ap_bcn_ie_c_ref.o NEW=rust/rtw_ap_bcn_ie.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_ap_bcn_ie.allow

rust-objects-rtw-ap-sta-info-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_AP_STA_INFO_TEST -DCONFIG_BEAMFORMING \
		-o tests/host/ap/ap_sta_info_c_ref.o core/rtw_ap_sta_info.c

rust-objects-rtw-ap-sta-info-rust-ref:
	rustc --edition 2021 -C opt-level=2 -C overflow-checks=on --cfg host_ap_sta_info_test \
		--emit=obj=tests/host/ap/ap_sta_info_rust_ref.o \
		--crate-type lib rust/rtw_ap_sta_info.rs

rust-check-symbols-rtw-ap-sta-info: rust-objects-rtw-ap-sta-info-c rust-objects-rtw-ap-sta-info-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/ap/ap_sta_info_c_ref.o NEW=tests/host/ap/ap_sta_info_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_ap_sta_info.allow

# W3-83 PR15: update_sta_info_apmode L1 (host C vs host Rust oracle).
rust-objects-rtw-ap-sta-info-apmode-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_AP_STA_INFO_APMODE_TEST \
		-o tests/host/ap/ap_sta_info_apmode_c_ref.o core/rtw_ap_sta_info_apmode.c

rust-objects-rtw-ap-sta-info-apmode-rust-ref:
	rustc --edition 2021 -C opt-level=2 -C overflow-checks=on --cfg host_ap_sta_info_apmode_test \
		--emit=obj=tests/host/ap/ap_sta_info_apmode_rust_ref.o \
		--crate-type lib rust/rtw_ap_sta_info_apmode.rs

rust-check-symbols-rtw-ap-sta-info-apmode: rust-objects-rtw-ap-sta-info-apmode-c rust-objects-rtw-ap-sta-info-apmode-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/ap/ap_sta_info_apmode_c_ref.o NEW=tests/host/ap/ap_sta_info_apmode_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_ap_sta_info_apmode.allow

# W3-82 PR8: expire asoc tick L1 (host C vs host Rust oracle).
rust-objects-rtw-ap-expire-asoc-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_AP_EXPIRE_ASOC_TEST \
		-o tests/host/ap/ap_expire_asoc_c_ref.o core/rtw_ap_expire_asoc.c

rust-objects-rtw-ap-expire-asoc-rust-ref:
	rustc --edition 2021 -C opt-level=2 -C overflow-checks=on --cfg host_ap_expire_asoc_test \
		--emit=obj=tests/host/ap/ap_expire_asoc_rust_ref.o \
		--crate-type lib rust/rtw_ap_expire_asoc.rs

rust-check-symbols-rtw-ap-expire-asoc: rust-objects-rtw-ap-expire-asoc-c rust-objects-rtw-ap-expire-asoc-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/ap/ap_expire_asoc_c_ref.o NEW=tests/host/ap/ap_expire_asoc_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_ap_expire_asoc.allow

# W3-82 PR9: expire auth list L1 (host C vs host Rust oracle).
rust-objects-rtw-ap-expire-auth-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_AP_EXPIRE_AUTH_TEST \
		-o tests/host/ap/ap_expire_auth_c_ref.o core/rtw_ap_expire_auth.c

rust-objects-rtw-ap-expire-auth-rust-ref:
	rustc --edition 2021 -C opt-level=2 -C overflow-checks=on --cfg host_ap_expire_auth_test \
		--emit=obj=tests/host/ap/ap_expire_auth_rust_ref.o \
		--crate-type lib rust/rtw_ap_expire_auth.rs

rust-check-symbols-rtw-ap-expire-auth: rust-objects-rtw-ap-expire-auth-c rust-objects-rtw-ap-expire-auth-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/ap/ap_expire_auth_c_ref.o NEW=tests/host/ap/ap_expire_auth_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_ap_expire_auth.allow

# W3-82 PR12: issue_aka_chk_frame L1 (host C vs host Rust oracle).
rust-objects-rtw-ap-aka-chk-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DCONFIG_ACTIVE_KEEP_ALIVE_CHECK -DHOST_AP_AKA_CHK_TEST \
		-o tests/host/ap/ap_aka_chk_c_ref.o core/rtw_ap_aka_chk.c

rust-objects-rtw-ap-aka-chk-rust-ref:
	rustc --edition 2021 -C opt-level=2 -C overflow-checks=on --cfg host_ap_aka_chk_test \
		--emit=obj=tests/host/ap/ap_aka_chk_rust_ref.o \
		--crate-type lib rust/rtw_ap_aka_chk.rs

rust-check-symbols-rtw-ap-aka-chk: rust-objects-rtw-ap-aka-chk-c rust-objects-rtw-ap-aka-chk-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/ap/ap_aka_chk_c_ref.o NEW=tests/host/ap/ap_aka_chk_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_ap_aka_chk.allow

# W3-82 PR15: rtw_check_restore_rf18 L1 (host C vs host Rust oracle).
rust-objects-rtw-ap-rf18-restore-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DRTW_CONFIG_RFREG18_WA -DHOST_AP_RF18_RESTORE_TEST \
		-o tests/host/ap/ap_rf18_restore_c_ref.o core/rtw_ap_rf18_restore.c

rust-objects-rtw-ap-rf18-restore-rust-ref:
	rustc --edition 2021 -C opt-level=2 -C overflow-checks=on --cfg host_ap_rf18_restore_test \
		--emit=obj=tests/host/ap/ap_rf18_restore_rust_ref.o \
		--crate-type lib rust/rtw_ap_rf18_restore.rs

rust-check-symbols-rtw-ap-rf18-restore: rust-objects-rtw-ap-rf18-restore-c rust-objects-rtw-ap-rf18-restore-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/ap/ap_rf18_restore_c_ref.o NEW=tests/host/ap/ap_rf18_restore_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_ap_rf18_restore.allow

# W3-82 PR20: expire_timeout_chk orchestrator L1 (host C vs host Rust ref).
rust-objects-rtw-ap-expire-timeout-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_AP_EXPIRE_TIMEOUT_TEST \
		-o tests/host/ap/ap_expire_timeout_c_ref.o core/rtw_ap_expire_timeout.c

rust-objects-rtw-ap-expire-timeout-rust-ref:
	rustc --edition 2021 -C opt-level=2 -C overflow-checks=on --cfg host_ap_expire_timeout_test \
		--emit=obj=tests/host/ap/ap_expire_timeout_rust_ref.o \
		--crate-type lib rust/rtw_ap_expire_timeout.rs

rust-check-symbols-rtw-ap-expire-timeout: rust-objects-rtw-ap-expire-timeout-c rust-objects-rtw-ap-expire-timeout-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/ap/ap_expire_timeout_c_ref.o NEW=tests/host/ap/ap_expire_timeout_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_ap_expire_timeout.allow

# W3-73 PR8: AP STA IE parse L1 (merged C oracle vs kbuild Rust object).
rust-objects-rtw-ap-sta-ie-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_AP_STA_IE_TEST \
		-o tests/host/ap/ap_sta_ie_cap_c_ref.o core/rtw_ap_sta_ie.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_AP_STA_IE_TEST \
		-o tests/host/ap/ap_sta_ie_rates_c_ref.o core/rtw_ap_sta_ie_rates.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_AP_STA_IE_TEST \
		-o tests/host/ap/ap_sta_ie_wmm_ht_c_ref.o core/rtw_ap_sta_ie_wmm_ht.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_AP_STA_IE_TEST -DCONFIG_RTW_MULTI_AP \
		-o tests/host/ap/ap_sta_ie_vht_multiap_c_ref.o core/rtw_ap_sta_ie_vht_multiap.c
	ld -r -o tests/host/ap/ap_sta_ie_c_ref.o tests/host/ap/ap_sta_ie_cap_c_ref.o \
		tests/host/ap/ap_sta_ie_rates_c_ref.o tests/host/ap/ap_sta_ie_wmm_ht_c_ref.o \
		tests/host/ap/ap_sta_ie_vht_multiap_c_ref.o

rust-objects-rtw-ap-sta-ie:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-ap-sta-ie"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_ap_sta_ie.o

rust-check-symbols-rtw-ap-sta-ie: rust-objects-rtw-ap-sta-ie-c rust-objects-rtw-ap-sta-ie
	$(MAKE) rust-check-symbols OLD=tests/host/ap/ap_sta_ie_c_ref.o NEW=rust/rtw_ap_sta_ie.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_ap_sta_ie.allow

# W3-74 PR6: STA security IE parse main fn L1 (C ref vs kbuild Rust object).
rust-objects-rtw-ap-sta-ie-sec-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-sign-compare -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_AP_STA_IE_SEC_TEST \
		-o tests/host/ap/ap_sta_ie_sec_c_ref.o core/rtw_ap_sta_ie_sec.c

rust-objects-rtw-ap-sta-ie-sec:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-ap-sta-ie-sec"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_ap_sta_ie_sec.o

rust-check-symbols-rtw-ap-sta-ie-sec: rust-objects-rtw-ap-sta-ie-sec-c rust-objects-rtw-ap-sta-ie-sec
	$(MAKE) rust-check-symbols OLD=tests/host/ap/ap_sta_ie_sec_c_ref.o NEW=rust/rtw_ap_sta_ie_sec.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_ap_sta_ie_sec.allow

# W3-69 PR4: peer-alive-only L1 (host C oracle vs kbuild Rust object).
rust-objects-rtw-mlme-ext-peer-alive:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-mlme-ext-peer-alive"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_mlme_ext_peer_alive.o
rust-objects-rtw-mlme-ext-peer-alive-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_MLME_EXT_PEER_ALIVE_TEST \
		-o tests/host/mlme_ext/peer_alive_c_ref.o core/rtw_mlme_ext_rest.c

rust-check-symbols-rtw-mlme-ext-peer-alive: rust-objects-rtw-mlme-ext-peer-alive-c rust-objects-rtw-mlme-ext-peer-alive
	$(MAKE) rust-check-symbols OLD=tests/host/mlme_ext/peer_alive_c_ref.o NEW=rust/rtw_mlme_ext_peer_alive.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_mlme_ext_peer_alive.allow

# W3-70 PR4: scan sparse/backop/timeout L1 (host C oracle vs kbuild Rust object).
rust-objects-rtw-mlme-ext-scan:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-mlme-ext-scan"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_mlme_ext_scan.o
rust-objects-rtw-mlme-ext-scan-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_MLME_EXT_SCAN_TEST -DCONFIG_SCAN_BACKOP -DCONFIG_P2P \
		-o tests/host/mlme_ext/scan_c_ref.o core/rtw_mlme_ext_rest.c

rust-check-symbols-rtw-mlme-ext-scan: rust-objects-rtw-mlme-ext-scan-c rust-objects-rtw-mlme-ext-scan
	$(MAKE) rust-check-symbols OLD=tests/host/mlme_ext/scan_c_ref.o NEW=rust/rtw_mlme_ext_scan.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_mlme_ext_scan.allow

# W3-71 PR3: pick_ch L1 (host C oracle vs kbuild Rust object).
rust-objects-rtw-mlme-ext-pick-ch:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-mlme-ext-pick-ch"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_mlme_ext_pick_ch.o
rust-objects-rtw-mlme-ext-pick-ch-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_MLME_EXT_SCAN_TEST -DCONFIG_SCAN_BACKOP -DCONFIG_P2P \
		-o tests/host/mlme_ext/pick_ch_c_ref.o core/rtw_mlme_ext_rest.c

rust-check-symbols-rtw-mlme-ext-pick-ch: rust-objects-rtw-mlme-ext-pick-ch-c rust-objects-rtw-mlme-ext-pick-ch
	$(MAKE) rust-check-symbols OLD=tests/host/mlme_ext/pick_ch_c_ref.o NEW=rust/rtw_mlme_ext_pick_ch.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_mlme_ext_pick_ch.allow

# W3-90 follow-up (#839): sitesurvey_cmd_hdl L1 (host C oracle vs kbuild Rust object).
rust-objects-rtw-mlme-ext-sitesurvey-cmd:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-mlme-ext-sitesurvey-cmd"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_mlme_ext_sitesurvey_cmd.o
rust-objects-rtw-mlme-ext-sitesurvey-cmd-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_MLME_EXT_SITESURVEY_CMD_TEST -DCONFIG_SCAN_BACKOP \
		-o tests/host/mlme_ext/sitesurvey_cmd_c_ref_shim.o \
		tests/host/mlme_ext/host_mlme_ext_sitesurvey_cmd_shim.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_MLME_EXT_SITESURVEY_CMD_TEST -DCONFIG_SCAN_BACKOP \
		-o tests/host/mlme_ext/sitesurvey_cmd_c_ref_oracle.o \
		tests/host/mlme_ext/sitesurvey_cmd_host_oracle.c
	ld -r -o tests/host/mlme_ext/sitesurvey_cmd_c_ref.o \
		tests/host/mlme_ext/sitesurvey_cmd_c_ref_oracle.o \
		tests/host/mlme_ext/sitesurvey_cmd_c_ref_shim.o

rust-check-symbols-rtw-mlme-ext-sitesurvey-cmd: rust-objects-rtw-mlme-ext-sitesurvey-cmd-c rust-objects-rtw-mlme-ext-sitesurvey-cmd
	$(MAKE) rust-check-symbols OLD=tests/host/mlme_ext/sitesurvey_cmd_c_ref_oracle.o NEW=rust/rtw_mlme_ext_sitesurvey_cmd.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_mlme_ext_sitesurvey_cmd.allow

# W3-72 PR5: band_ie L1 (host C oracle vs kbuild Rust object).
rust-objects-rtw-mlme-ext-band-ie:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-mlme-ext-band-ie"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_mlme_ext_band_ie.o
rust-objects-rtw-mlme-ext-band-ie-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/tests/host/wlan_util \
		-I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_MLME_EXT_BAND_IE_TEST \
		-o tests/host/mlme_ext/band_ie_c_ref.o core/rtw_mlme_ext_rest.c

rust-check-symbols-rtw-mlme-ext-band-ie: rust-objects-rtw-mlme-ext-band-ie-c rust-objects-rtw-mlme-ext-band-ie
	$(MAKE) rust-check-symbols OLD=tests/host/mlme_ext/band_ie_c_ref.o NEW=rust/rtw_mlme_ext_band_ie.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_mlme_ext_band_ie.allow

# W3-56 PR3: op_class_pref-only L1 (host C oracle vs host Rust oracle).
rust-objects-rtw-rf-op-class-pref-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_RF_OP_CLASS_PREF_TEST -o tests/host/rf/op_class_pref_c_ref.o core/rtw_rf_op_class_pref.c

rust-objects-rtw-rf-op-class-pref-rust-ref:
	rustc -C opt-level=2 -C overflow-checks=on --cfg host_rf_op_class_pref_test \
		--emit=obj=tests/host/rf/op_class_pref_rust_ref.o \
		--crate-type lib rust/rtw_rf_op_class_pref.rs

rust-check-symbols-rtw-rf-op-class-pref: rust-objects-rtw-rf-op-class-pref-c rust-objects-rtw-rf-op-class-pref-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/rf/op_class_pref_c_ref.o NEW=tests/host/rf/op_class_pref_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_rf_op_class_pref.allow

# W3-57 PR3: op_class_dump-only L1 (host C oracle vs host Rust oracle).
rust-objects-rtw-rf-op-class-dump-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_RF_OP_CLASS_DUMP_TEST \
		-o tests/host/rf/op_class_dump_c_ref.o core/rtw_rf_op_class_dump.c

rust-objects-rtw-rf-op-class-dump-rust-ref:
	rustc -C opt-level=2 -C overflow-checks=on --cfg host_rf_op_class_dump_test --cfg config_rtw_debug \
		--emit=obj=tests/host/rf/op_class_dump_rust_ref.o \
		--crate-type lib rust/rtw_rf_op_class_dump.rs

rust-check-symbols-rtw-rf-op-class-dump: rust-objects-rtw-rf-op-class-dump-c rust-objects-rtw-rf-op-class-dump-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/rf/op_class_dump_c_ref.o NEW=tests/host/rf/op_class_dump_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_rf_op_class_dump.allow

# W3-58 PR3: dump_txpwr_lmt-only L1 (host C oracle vs host Rust oracle).
rust-objects-rtw-rf-dump-txpwr-lmt-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DCONFIG_TXPWR_LIMIT -DHOST_RF_DUMP_TXPWR_LMT_TEST \
		-Wno-format-truncation -Wno-unused-but-set-variable \
		-o tests/host/rf/dump_txpwr_lmt_c_ref.o core/rtw_rf_dump_txpwr_lmt.c

rust-objects-rtw-rf-dump-txpwr-lmt-rust-ref:
	rustc -C opt-level=2 -C overflow-checks=on --cfg host_rf_dump_txpwr_lmt_test \
		--cfg txpwr_limit --cfg ieee80211_band_5ghz \
		--emit=obj=tests/host/rf/dump_txpwr_lmt_rust_ref.o \
		--crate-type lib rust/rtw_rf_dump_txpwr_lmt.rs

rust-check-symbols-rtw-rf-dump-txpwr-lmt: rust-objects-rtw-rf-dump-txpwr-lmt-c rust-objects-rtw-rf-dump-txpwr-lmt-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/rf/dump_txpwr_lmt_c_ref.o NEW=tests/host/rf/dump_txpwr_lmt_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_rf_dump_txpwr_lmt.allow

# W3-59 PR3: kfree TX gain L1 (host C oracle vs host Rust oracle for get helper).
rust-objects-rtw-rf-kfree-tx-gain-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_RF_KFREE_TX_GAIN_TEST -Wno-unused-but-set-variable \
		-o tests/host/rf/kfree_tx_gain_c_ref.o core/rtw_rf_kfree_tx_gain.c

rust-objects-rtw-rf-kfree-tx-gain-rust-ref:
	rustc -C opt-level=2 -C overflow-checks=on --cfg host_rf_kfree_tx_gain_test --cfg rf_power_trim \
		--emit=obj=tests/host/rf/kfree_tx_gain_rust_ref.o \
		--crate-type lib rust/rtw_rf_kfree_tx_gain.rs

rust-check-symbols-rtw-rf-kfree-tx-gain: rust-objects-rtw-rf-kfree-tx-gain-c rust-objects-rtw-rf-kfree-tx-gain-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/rf/kfree_tx_gain_c_ref.o NEW=tests/host/rf/kfree_tx_gain_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_rf_kfree_tx_gain.allow

# W3-60 PR4: cmd/evt priv init/teardown L1 (host C oracle vs host Rust oracle).
rust-objects-rtw-cmd-rest-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_CMD_PRIV_TEST -o tests/host/cmd/cmd_priv_c_ref.o core/rtw_cmd_priv.c

rust-objects-rtw-cmd-rest-rust-ref:
	rustc -C opt-level=2 -C overflow-checks=on \
		--cfg host_cmd_priv_test --cfg event_thread_mode --cfg c2h_wk \
		--emit=obj=tests/host/cmd/cmd_priv_rust_ref.o \
		--crate-type lib rust/rtw_cmd_rest.rs

rust-check-symbols-rtw-cmd-rest: rust-objects-rtw-cmd-rest-c rust-objects-rtw-cmd-rest-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/cmd/cmd_priv_c_ref.o NEW=tests/host/cmd/cmd_priv_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_cmd_rest.allow ALLOW_VACUOUS=1

# W3-123 PR3: mi netif buddy leaf L1 (C ref vs rust/rtw_mi.o).
rust-objects-rtw-mi-netif-leaf:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-rtw-mi-netif-leaf"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_mi.o

rust-objects-rtw-mi-netif-leaf-c:
	gcc -c -Wall -Wextra -Werror -O2 \
		-o tests/host/mi/mi_netif_buddy_kern_c_ref.o \
		tests/host/mi/mi_netif_buddy_kern_c_ref.c

rust-check-symbols-rtw-mi-netif-leaf: rust-objects-rtw-mi-netif-leaf-c rust-objects-rtw-mi-netif-leaf
	$(MAKE) rust-check-symbols OLD=tests/host/mi/mi_netif_buddy_kern_c_ref.o NEW=rust/rtw_mi.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_mi_netif_leaf.allow ALLOW_VACUOUS=1

# W3-198: dump_mi_status leaf L1 (C ref vs rust/rtw_mi.o).
rust-objects-rtw-mi-dump-leaf:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-rtw-mi-dump-leaf"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_mi.o

rust-objects-rtw-mi-dump-leaf-c:
	gcc -c -Wall -Wextra -Werror -O2 \
		-o tests/host/mi/mi_dump_status_kern_c_ref.o \
		tests/host/mi/mi_dump_status_kern_c_ref.c

rust-check-symbols-rtw-mi-dump-leaf: rust-objects-rtw-mi-dump-leaf-c rust-objects-rtw-mi-dump-leaf
	$(MAKE) rust-check-symbols OLD=tests/host/mi/mi_dump_status_kern_c_ref.o NEW=rust/rtw_mi.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_mi_dump_leaf.allow ALLOW_VACUOUS=1

# W3-199: scan abort + drv thread leaf L1 (C ref vs rust/rtw_mi.o).
rust-objects-rtw-mi-scan-drv-leaf:
	@test -n "$(KDIR)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-rtw-mi-scan-drv-leaf"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_mi.o

rust-objects-rtw-mi-scan-drv-leaf-c:
	gcc -c -Wall -Wextra -Werror -O2 \
		-o tests/host/mi/mi_scan_drv_kern_c_ref.o \
		tests/host/mi/mi_scan_drv_kern_c_ref.c

rust-check-symbols-rtw-mi-scan-drv-leaf: rust-objects-rtw-mi-scan-drv-leaf-c rust-objects-rtw-mi-scan-drv-leaf
	$(MAKE) rust-check-symbols OLD=tests/host/mi/mi_scan_drv_kern_c_ref.o NEW=rust/rtw_mi.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_mi_scan_drv_leaf.allow ALLOW_VACUOUS=1

rust-objects-rtw-mi-timer-intf-leaf:
	@test -n "$(KSRC)" || { \
		echo "Usage: make KDIR=/path/to/rust-enabled-kernel LLVM=1 rust-objects-rtw-mi-timer-intf-leaf"; \
		exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_mi.o

rust-objects-rtw-mi-timer-intf-leaf-c:
	gcc -c -Wall -Wextra -Werror -O2 \
		-o tests/host/mi/mi_timer_intf_kern_c_ref.o \
		tests/host/mi/mi_timer_intf_kern_c_ref.c

rust-check-symbols-rtw-mi-timer-intf-leaf: rust-objects-rtw-mi-timer-intf-leaf-c rust-objects-rtw-mi-timer-intf-leaf
	$(MAKE) rust-check-symbols OLD=tests/host/mi/mi_timer_intf_kern_c_ref.o NEW=rust/rtw_mi.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_mi_timer_intf_leaf.allow ALLOW_VACUOUS=1

rust-objects-rtw-cmd-queue-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_CMD_QUEUE_TEST -DCONFIG_EVENT_THREAD_MODE \
		-o tests/host/cmd/cmd_queue_c_ref.o core/rtw_cmd_queue.c

rust-objects-rtw-cmd-queue-rust-ref:
	rustc -C opt-level=2 -C overflow-checks=on \
		--cfg host_cmd_queue_test --cfg event_thread_mode --cfg rust_cmd_queue \
		--emit=obj=tests/host/cmd/cmd_queue_rust_ref.o \
		--crate-type lib rust/rtw_cmd_rest.rs

rust-check-symbols-rtw-cmd-queue: rust-objects-rtw-cmd-queue-c rust-objects-rtw-cmd-queue-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/cmd/cmd_queue_c_ref.o NEW=tests/host/cmd/cmd_queue_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_cmd_queue.allow ALLOW_VACUOUS=1

# W3-91 PR4: cmd thread loop L1 (host kernel-TU C oracle vs host Rust oracle).
rust-objects-rtw-cmd-thread-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_CMD_THREAD_TEST -o tests/host/cmd/cmd_thread_c_ref.o core/rtw_cmd_thread.c

rust-objects-rtw-cmd-thread-rust-ref:
	rustc -C opt-level=2 -C overflow-checks=on \
		--cfg host_cmd_thread_test --cfg rust_cmd_thread --cfg rust_cmd_thread_loop \
		--emit=obj=tests/host/cmd/cmd_thread_rust_ref.o \
		--crate-type lib rust/rtw_cmd_rest.rs

rust-check-symbols-rtw-cmd-thread: rust-objects-rtw-cmd-thread-c rust-objects-rtw-cmd-thread-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/cmd/cmd_thread_c_ref.o NEW=tests/host/cmd/cmd_thread_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_cmd_thread.allow

# W3-118 PR4: odm phydm init L1 (host C oracle vs rust/rtw_odm.o).
rust-objects-rtw-odm-phydm-init:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-odm-phydm-init"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_odm.o
rust-objects-rtw-odm-phydm-init-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_ODM_PHYDM_INIT_TEST \
		-o tests/host/odm/odm_phydm_init_c_ref.o core/rtw_odm_phydm_init.c
rust-check-symbols-rtw-odm-phydm-init: rust-objects-rtw-odm-phydm-init-c rust-objects-rtw-odm-phydm-init
	$(MAKE) rust-check-symbols OLD=tests/host/odm/odm_phydm_init_c_ref.o NEW=rust/rtw_odm.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_odm_phydm_init.allow ALLOW_VACUOUS=1


# W3-39: host C oracle recv_rest vs rust/rtw_recv.o.
rust-objects-rtw-recv:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-recv"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_recv.o
rust-objects-rtw-recv-rest-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_RECV_TEST -DHOST_RECV_WFD_TEST -o tests/host/recv/recv_rest_c_ref.o core/rtw_recv_rest.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_RECV_TEST -DHOST_RECV_LLC_TEST -o tests/host/recv/recv_llc_c_ref.o core/rtw_recv_llc_rest.c
rust-check-symbols-rtw-recv: rust-objects-rtw-recv-rest-c rust-objects-rtw-recv-pn-rest-c rust-objects-rtw-recv
	$(MAKE) rust-check-symbols OLD=tests/host/recv/recv_rest_c_ref.o NEW=rust/rtw_recv.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_recv.allow ALLOW_VACUOUS=1
	$(MAKE) rust-check-symbols OLD=tests/host/recv/recv_llc_c_ref.o NEW=rust/rtw_recv.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_recv_llc.allow ALLOW_VACUOUS=1
	$(MAKE) rust-check-symbols OLD=tests/host/recv/recv_pn_c_ref.o NEW=rust/rtw_recv.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_recv_pn.allow ALLOW_VACUOUS=1
rust-objects-rtw-recv-pn-rest-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_RECV_TEST -DHOST_RECV_PN_TEST -o tests/host/recv/recv_pn_c_ref.o core/rtw_recv_pn_rest.c
rust-check-symbols-rtw-recv-pn: rust-objects-rtw-recv-pn-rest-c rust-objects-rtw-recv
	$(MAKE) rust-check-symbols OLD=tests/host/recv/recv_pn_c_ref.o NEW=rust/rtw_recv.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_recv_pn.allow ALLOW_VACUOUS=1

# W3-85 PR1: count_rx_stats host L1 (C vs Rust oracle).
rust-objects-rtw-recv-sta-count-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_RECV_STA_TEST -DHOST_RECV_STA_RUST_VALIDATE \
		-o tests/host/recv/recv_sta_count_c_ref.o core/rtw_recv_sta_rest.c

rust-objects-rtw-recv-sta-count-rust-ref:
	rustc --edition 2021 -C opt-level=2 -C overflow-checks=on --cfg host_recv_sta_test \
		--emit=obj=tests/host/recv/recv_sta_count_rust_ref.o \
		--crate-type lib rust/rtw_recv_sta_count.rs

rust-check-symbols-rtw-recv-sta-count: rust-objects-rtw-recv-sta-count-c rust-objects-rtw-recv-sta-count-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/recv/recv_sta_count_c_ref.o NEW=tests/host/recv/recv_sta_count_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_recv_sta_count.allow ALLOW_VACUOUS=1

rust-objects-rtw-recv-sta-validate-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/core \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_RECV_STA_TEST -DHOST_RECV_STA_RUST_COUNT \
		-o tests/host/recv/recv_sta_validate_c_ref.o core/rtw_recv_sta_rest.c
rust-objects-rtw-recv-sta-validate-rust-ref:
	rustc --edition 2021 -C opt-level=2 -C overflow-checks=on --cfg host_recv_sta_test \
		--emit=obj=tests/host/recv/recv_sta_validate_rust_ref.o \
		--crate-type lib rust/rtw_recv_sta_validate.rs
rust-check-symbols-rtw-recv-sta-validate: rust-objects-rtw-recv-sta-validate-c rust-objects-rtw-recv-sta-validate-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/recv/recv_sta_validate_c_ref.o NEW=tests/host/recv/recv_sta_validate_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_recv_sta_count.allow ALLOW_VACUOUS=1

# W3-85 PR3: kernel object L1 (host C ref vs kbuild Rust).
rust-objects-rtw-recv-sta-count-kern:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-recv-sta-count-kern"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_recv_sta_count.o
rust-check-symbols-rtw-recv-sta-count-kern: rust-objects-rtw-recv-sta-count-c rust-objects-rtw-recv-sta-count-kern
	$(MAKE) rust-check-symbols OLD=tests/host/recv/recv_sta_count_c_ref.o NEW=rust/rtw_recv_sta_count.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_recv_sta_count.allow ALLOW_VACUOUS=1

rust-objects-rtw-recv-sta-validate-kern:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-recv-sta-validate-kern"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_recv_sta_validate.o
rust-check-symbols-rtw-recv-sta-validate-kern: rust-objects-rtw-recv-sta-validate-c rust-objects-rtw-recv-sta-validate-kern
	$(MAKE) rust-check-symbols OLD=tests/host/recv/recv_sta_validate_c_ref.o NEW=rust/rtw_recv_sta_validate.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_recv_sta_count.allow ALLOW_VACUOUS=1

# W3-171/W3-176: host C oracle vs rust/rtw_recv_bh_dbg.o (DBG_RX_BH_TRACKING).
rust-objects-rtw-recv-bh-dbg:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-recv-bh-dbg"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_recv_bh_dbg.o
rust-objects-rtw-recv-bh-dbg-c:
	@mkdir -p tests/host/recv
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-DDBG_RX_BH_TRACKING=1 \
		-o tests/host/recv/debug_rx_bh_tk_dump_c_ref.o \
		tests/host/recv/debug_rx_bh_tk_c_oracle.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-DDBG_RX_BH_TRACKING=1 \
		-o tests/host/recv/debug_rx_bh_tk_setters_c_ref.o \
		tests/host/recv/debug_rx_bh_tk_setters_c_oracle.c
	ld -r tests/host/recv/debug_rx_bh_tk_dump_c_ref.o \
		tests/host/recv/debug_rx_bh_tk_setters_c_ref.o \
		-o tests/host/recv/debug_rx_bh_tk_c_ref.o
# W3-178: host C ref vs rust/rtw_recv_signal (tables).
rust-objects-rtw-recv-signal-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include \
		-DHOST_RECV_SIGNAL_KERNEL_NAMES \
		-o tests/host/recv/recv_signal_c_ref.o tests/host/recv/host_recv_signal_oracle.c
rust-objects-rtw-recv-signal-rust-ref:
	rustc --edition 2021 -C opt-level=2 -C overflow-checks=on --cfg tdls \
		--emit=obj=tests/host/recv/recv_signal_rust_ref.o \
		--crate-type lib rust/rtw_recv_signal.rs
rust-check-symbols-rtw-recv-signal: rust-objects-rtw-recv-signal-c rust-objects-rtw-recv-signal-rust-ref
	$(MAKE) rust-check-symbols OLD=tests/host/recv/recv_signal_c_ref.o NEW=tests/host/recv/recv_signal_rust_ref.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_recv_signal.allow ALLOW_VACUOUS=1
rust-objects-rtw-recv-signal-kern:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-recv-signal-kern"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_recv_signal.o
rust-check-symbols-rtw-recv-signal-kern: rust-objects-rtw-recv-signal-c rust-objects-rtw-recv-signal-kern
	$(MAKE) rust-check-symbols OLD=tests/host/recv/recv_signal_c_ref.o NEW=rust/rtw_recv_signal.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_recv_signal.allow ALLOW_VACUOUS=1

rust-check-symbols-rtw-recv-bh-dbg: rust-objects-rtw-recv-bh-dbg-c rust-objects-rtw-recv-bh-dbg
	$(MAKE) rust-check-symbols OLD=tests/host/recv/debug_rx_bh_tk_c_ref.o NEW=rust/rtw_recv_bh_dbg.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_recv_bh_dbg.allow ALLOW_VACUOUS=1

# W3-177: host C oracle vs rust/rtw_recv_ap_ps.o (CONFIG_AP_MODE).
rust-objects-rtw-recv-ap-ps:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-recv-ap-ps"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_recv_ap_ps.o
rust-objects-rtw-recv-ap-ps-c:
	@mkdir -p tests/host/recv
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-o tests/host/recv/debug_recv_ap_ps_oracle.o \
		tests/host/recv/debug_recv_ap_ps_c_oracle.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/recv/debug_recv_ap_ps_stubs.o \
		tests/host/recv/debug_recv_ap_ps_c_ref_stubs.c
	ld -r tests/host/recv/debug_recv_ap_ps_oracle.o \
		tests/host/recv/debug_recv_ap_ps_stubs.o \
		-o tests/host/recv/debug_recv_ap_ps_c_ref.o
rust-check-symbols-rtw-recv-ap-ps: rust-objects-rtw-recv-ap-ps-c rust-objects-rtw-recv-ap-ps
	$(MAKE) rust-check-symbols OLD=tests/host/recv/debug_recv_ap_ps_c_ref.o NEW=rust/rtw_recv_ap_ps.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_recv_ap_ps.allow ALLOW_VACUOUS=1

# W3-40: host C oracle xmit_rest vs rust/rtw_xmit.o.
rust-objects-rtw-xmit:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-xmit"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_xmit.o
rust-objects-rtw-xmit-rest-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_XMIT_TEST -o tests/host/xmit/xmit_rest_c_ref.o core/rtw_xmit_rest.c
rust-check-symbols-rtw-xmit: rust-objects-rtw-xmit-rest-c rust-objects-rtw-xmit
	$(MAKE) rust-check-symbols OLD=tests/host/xmit/xmit_rest_c_ref.o NEW=rust/rtw_xmit.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_xmit.allow ALLOW_VACUOUS=1

rust-objects-rtw-xmit-qos-rest-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_XMIT_QOS_TEST -o tests/host/xmit/xmit_qos_c_ref.o core/rtw_xmit_qos_rest.c
rust-check-symbols-rtw-xmit-qos: rust-objects-rtw-xmit-qos-rest-c rust-objects-rtw-xmit
	$(MAKE) rust-check-symbols OLD=tests/host/xmit/xmit_qos_c_ref.o NEW=rust/rtw_xmit.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_xmit_qos.allow ALLOW_VACUOUS=1

rust-objects-rtw-xmit-sctx-rest-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_XMIT_SCTX_TEST -o tests/host/xmit/xmit_sctx_c_ref.o core/rtw_xmit_sctx_rest.c
rust-check-symbols-rtw-xmit-sctx: rust-objects-rtw-xmit-sctx-rest-c rust-objects-rtw-xmit
	$(MAKE) rust-check-symbols OLD=tests/host/xmit/xmit_sctx_c_ref.o NEW=rust/rtw_xmit.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_xmit_sctx.allow ALLOW_VACUOUS=1

rust-objects-rtw-xmit-update-attrib-rest-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_XMIT_UPDATE_ATTRIB_TEST -o tests/host/xmit/xmit_update_attrib_c_ref.o \
		core/rtw_xmit_update_attrib_rest.c
rust-objects-rtw-xmit-update-attrib:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-xmit-update-attrib"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_xmit_update_attrib_kern.o
rust-check-symbols-rtw-xmit-update-attrib: rust-objects-rtw-xmit-update-attrib-rest-c rust-objects-rtw-xmit-update-attrib
	$(MAKE) rust-check-symbols OLD=tests/host/xmit/xmit_update_attrib_c_ref.o NEW=rust/rtw_xmit_update_attrib_kern.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_xmit_update_attrib.allow ALLOW_VACUOUS=1
# W3-50: host C oracle iol_rest vs rust/rtw_iol_rest.o.
rust-objects-rtw-iol-rest:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-iol-rest"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_iol_rest.o
rust-objects-rtw-iol-rest-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/include \
		-include $(shell pwd)/tests/host/include/host_autoconf.h \
		-DHOST_IOL_TEST -o tests/host/iol/iol_rest_c_ref.o core/rtw_iol_rest.c
rust-check-symbols-rtw-iol-rest: rust-objects-rtw-iol-rest-c rust-objects-rtw-iol-rest
	$(MAKE) rust-check-symbols OLD=tests/host/iol/iol_rest_c_ref.o NEW=rust/rtw_iol_rest.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_iol_rest.allow ALLOW_VACUOUS=1

# W3-137: rtw_btcoex_wifionly stubs L1 (host C ref vs rust/rtw_btcoex_wifionly.o).
rust-objects-rtw-btcoex-wifionly:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-btcoex-wifionly"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_btcoex_wifionly.o
rust-objects-rtw-btcoex-wifionly-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/btcoex/btcoex_wifionly_c_ref.o tests/host/btcoex/btcoex_wifionly_c_ref.c
rust-check-symbols-rtw-btcoex-wifionly: rust-objects-rtw-btcoex-wifionly-c rust-objects-rtw-btcoex-wifionly
	$(MAKE) rust-check-symbols OLD=tests/host/btcoex/btcoex_wifionly_c_ref.o NEW=rust/rtw_btcoex_wifionly.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_btcoex_wifionly.allow ALLOW_VACUOUS=1

# W3-95 PR3: host C oracle (sreset lifecycle shim) vs rust/rtw_sreset.o.
rust-objects-rtw-sreset:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-sreset"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_sreset.o
rust-objects-rtw-sreset-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-const-variable -O2 \
		-I tests/host/include -I include \
		-include tests/host/include/host_autoconf.h \
		-DHOST_SRESET_TEST -o tests/host/sreset/sreset_lifecycle_c_ref.o \
		tests/host/sreset/host_sreset_lifecycle_shim.c
rust-check-symbols-rtw-sreset: rust-objects-rtw-sreset-c rust-objects-rtw-sreset
	$(MAKE) rust-check-symbols OLD=tests/host/sreset/sreset_lifecycle_c_ref.o NEW=rust/rtw_sreset.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_sreset.allow ALLOW_VACUOUS=1

# W4-01: host C oracle (hw_rate_to_m_rate) vs rust/hal_com.o.
rust-objects-hal-com:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-hal-com"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) CONFIG_GPIO_WAKEUP=y CONFIG_GPIO_API=y CONFIG_TSF_RESET_OFFLOAD=y -C $(KSRC) M=$(shell pwd) rust/hal_com.o
# W4-146: multi-port profile for PS rsvd L1 (NEW must export rtw_set_ps_rsvd_page).
_hal_com_l1_multi_port_cflags := -DCONFIG_CONCURRENT_MODE
rust-objects-hal-com-ps-rsvd-l1:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-hal-com-ps-rsvd-l1"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) CONFIG_GPIO_WAKEUP=y CONFIG_GPIO_API=y CONFIG_TSF_RESET_OFFLOAD=y \
		USER_EXTRA_CFLAGS='$(_hal_com_l1_multi_port_cflags)' \
		-C $(KSRC) M=$(shell pwd) rust/hal_com.o

# W4-123: L1 OLD ref for rtw_hal_switch_gpio_wl_ctrl (rust-objects-hal-com-c runs outside KERNELRELEASE).
_rust_cfg_gpio_wakeup_l1 :=
ifeq ($(CONFIG_GPIO_WAKEUP), y)
_rust_cfg_gpio_wakeup_l1 := y
endif
ifneq ($(filter -DCONFIG_GPIO_WAKEUP,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_gpio_wakeup_l1 := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_GPIO_WAKEUP\b' include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_gpio_wakeup_l1 := y
endif
HAL_COM_L1_GPIO_WAKEUP_REF := $(if $(_rust_cfg_gpio_wakeup_l1),tests/host/hal/hal_com_gpio_wakeup_l1_ref.o,)
_rust_cfg_gpio_api_l1 :=
ifeq ($(CONFIG_GPIO_API), y)
_rust_cfg_gpio_api_l1 := y
endif
ifneq ($(filter -DCONFIG_GPIO_API,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_gpio_api_l1 := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_GPIO_API\b' include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_gpio_api_l1 := y
endif
HAL_COM_L1_GPIO_API_REF := $(if $(_rust_cfg_gpio_api_l1),tests/host/hal/hal_com_gpio_api_l1_ref.o,)
# W4-143: L1 OLD ref for rtw_hal_reset_tsf (rust-objects-hal-com-c runs outside KERNELRELEASE).
_rust_cfg_tsf_reset_offload_l1 :=
ifeq ($(CONFIG_TSF_RESET_OFFLOAD), y)
_rust_cfg_tsf_reset_offload_l1 := y
endif
ifneq ($(filter -DCONFIG_TSF_RESET_OFFLOAD,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_tsf_reset_offload_l1 := y
endif
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_TSF_RESET_OFFLOAD\b' include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_tsf_reset_offload_l1 := y
endif
HAL_COM_L1_TSF_RESET_REF := $(if $(_rust_cfg_tsf_reset_offload_l1),tests/host/hal/hal_com_tsf_reset_l1_ref.o,)
# W4-147: L1 OLD ref for rtw_set_p2p_ps_offload_cmd (rust-objects-hal-com-c runs outside KERNELRELEASE).
_rust_cfg_p2p_ps_l1 :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+CONFIG_P2P_PS\b' include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_p2p_ps_l1 := y
endif
ifneq ($(filter -DCONFIG_P2P_PS,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_p2p_ps_l1 := y
endif
HAL_COM_L1_P2P_PS_REF := $(if $(_rust_cfg_p2p_ps_l1),tests/host/hal/hal_com_p2p_ps_l1_ref.o,)
# W4-146: L1 OLD ref for rtw_set_ps_rsvd_page (this block runs outside KERNELRELEASE).
_rust_cfg_fw_multi_port_l1 :=
ifneq ($(filter -DCONFIG_FW_MULTI_PORT_SUPPORT,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_fw_multi_port_l1 := y
endif
ifneq ($(filter -DCONFIG_CONCURRENT_MODE,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),)
_rust_cfg_fw_multi_port_l1 := y
endif
HAL_COM_L1_DFT_PORT := $(if $(_rust_cfg_fw_multi_port_l1),tests/host/hal/hal_com_dft_port_l1_ref.o,)
HAL_COM_L1_PS_RSVD := $(if $(_rust_cfg_fw_multi_port_l1),tests/host/hal/hal_com_ps_rsvd_l1_ref.o,)
HAL_COM_L1_RCR_REF := tests/host/hal/hal_com_rcr_l1_ref.o
HAL_COM_L1_TSF_IFACE_REF := tests/host/hal/hal_com_tsf_l1_ref.o
HAL_COM_L1_FW_AOAC_RSVD_REF := tests/host/hal/hal_com_fw_aoac_rsvd_l1_ref.o
_rust_cfg_dbg_fw_debug_msg_pkt_l1 := $(_rust_cfg_dbg_fw_debug_msg_pkt)
ifneq ($(filter -DDBG_FW_DEBUG_MSG_PKT,$(USER_EXTRA_CFLAGS)),)
_rust_cfg_dbg_fw_debug_msg_pkt_l1 := y
endif
HAL_COM_L1_FW_DBG_H2C_REF := $(if $(_rust_cfg_dbg_fw_debug_msg_pkt_l1),tests/host/hal/hal_com_fw_dbg_h2c_l1_ref.o,)
HAL_COM_L1_BF_REF := tests/host/hal/hal_com_bf_l1_ref.o
# W4-135: HALMAC BSSID setter kernel swap (HALMAC profile).
_rust_cfg_hal_com_halmac_identity_l1 :=
ifneq ($(shell grep -Eq '^\s*#\s*define\s+RTW_HALMAC' $(src)/include/autoconf.h 2>/dev/null && echo y),)
_rust_cfg_hal_com_halmac_identity_l1 := y
endif
HAL_COM_L1_HALMAC_IDENTITY_REF := $(if $(_rust_cfg_hal_com_halmac_identity_l1),tests/host/hal/hal_com_halmac_identity_l1_ref.o,)

rust-objects-hal-com-c:
	@mkdir -p tests/host/hal
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/include \
		-o tests/host/hal/hal_hw_rate_c_ref.o tests/host/hal/hal_hw_rate_c_oracle.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/include \
		-o tests/host/hal/hal_rsvd_page_c_ref.o tests/host/hal/hal_rsvd_page_c_oracle.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/include \
		-o tests/host/hal/hal_dump_chip_info_c_ref.o \
		tests/host/hal/hal_dump_chip_info_c_oracle.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/include \
		-o tests/host/hal/hal_mrate_to_hw_rate_c_ref.o \
		tests/host/hal/hal_mrate_to_hw_rate_c_oracle.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/include \
		-o tests/host/hal/hal_set_brate_cfg_c_ref.o \
		tests/host/hal/hal_set_brate_cfg_c_oracle.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/include \
		-o tests/host/hal/hal_is_legal_channel_c_ref.o \
		tests/host/hal/hal_is_legal_channel_c_oracle.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/include \
		-o tests/host/hal/hal_mapping_out_pipe_c_ref.o \
		tests/host/hal/hal_mapping_out_pipe_c_oracle.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/include \
		-o tests/host/hal/hal_mgntframe_raid_c_ref.o \
		tests/host/hal/hal_mgntframe_raid_c_oracle.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/include \
		-o tests/host/hal/hal_update_sta_wset_mimo_c_ref.o \
		tests/host/hal/hal_update_sta_wset_mimo_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/include \
		-o tests/host/hal/hal_update_sta_smps_rate_c_ref.o \
		tests/host/hal/hal_update_sta_smps_rate_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/include \
		-o tests/host/hal/hal_com_update_sta_ra_info_c_ref.o \
		tests/host/hal/hal_com_update_sta_ra_info_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/include \
		-o tests/host/hal/hal_hdata_rate_c_ref.o \
		tests/host/hal/hal_hdata_rate_c_oracle.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_dump_fw_info_l1_ref.o \
		tests/host/hal/hal_dump_fw_info_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_dump_tx_aclt_force_val_l1_ref.o \
		tests/host/hal/hal_dump_tx_aclt_force_val_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_dump_tx_aclt_confs_l1_ref.o \
		tests/host/hal/hal_dump_tx_aclt_confs_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_dump_hal_spec_l1_ref.o \
		tests/host/hal/hal_dump_hal_spec_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_dump_tx_fifo_l1_ref.o \
		tests/host/hal/hal_dump_tx_fifo_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-DCONFIG_RTW_DEBUG -DCONFIG_PROC_DEBUG -DCONFIG_SUPPORT_FIFO_DUMP \
		-o tests/host/hal/hal_com_get_rsvd_page_l1_ref.o \
		tests/host/hal/hal_com_get_rsvd_page_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_c2h_evt_l1_ref.o \
		tests/host/hal/hal_com_c2h_evt_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_get_port_defaults_l1_ref.o \
		tests/host/hal/hal_com_get_port_defaults_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_hw_port_ctrl_l1_ref.o \
		tests/host/hal/hal_com_hw_port_ctrl_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_c2h_iqk_offload_l1_ref.o \
		tests/host/hal/hal_com_c2h_iqk_offload_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_c2h_debug_leaf_l1_ref.o \
		tests/host/hal/hal_com_c2h_debug_leaf_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_reqtxrpt_mi_mac_l1_ref.o \
		tests/host/hal/hal_com_reqtxrpt_mi_mac_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_sec_cam_rw_l1_ref.o \
		tests/host/hal/hal_com_sec_cam_rw_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_customer_str_l1_ref.o \
		tests/host/hal/hal_com_customer_str_l1_ref.c
ifneq ($(_rust_cfg_rtw_per_cmd_fw),)
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_req_per_rpt_l1_ref.o \
		tests/host/hal/hal_com_req_per_rpt_l1_ref.c
endif
ifneq ($(_rust_cfg_fw_multi_port_l1),)
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_dft_port_l1_ref.o \
		tests/host/hal/hal_com_dft_port_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_ps_rsvd_l1_ref.o \
		tests/host/hal/hal_com_ps_rsvd_l1_ref.c
endif
ifneq ($(_rust_cfg_mbssid_cam),)
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_mbid_cam_l1_ref.o \
		tests/host/hal/hal_com_mbid_cam_l1_ref.c
endif
ifneq ($(_rust_cfg_tsf_reset_offload_l1),)
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_tsf_reset_l1_ref.o \
		tests/host/hal/hal_com_tsf_reset_l1_ref.c
endif
ifneq ($(_rust_cfg_p2p_ps_l1),)
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_p2p_ps_l1_ref.o \
		tests/host/hal/hal_com_p2p_ps_l1_ref.c
endif
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_fw_aoac_rsvd_l1_ref.o \
		tests/host/hal/hal_com_fw_aoac_rsvd_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_fw_dbg_h2c_l1_ref.o \
		tests/host/hal/hal_com_fw_dbg_h2c_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_bf_l1_ref.o \
		tests/host/hal/hal_com_bf_l1_ref.c
ifneq ($(_rust_cfg_gpio_wakeup_l1),)
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_gpio_wakeup_l1_ref.o \
		tests/host/hal/hal_com_gpio_wakeup_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_gpio_pin_l1_ref.o \
		tests/host/hal/hal_com_gpio_pin_l1_ref.c
endif
ifneq ($(_rust_cfg_gpio_api_l1),)
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_gpio_api_l1_ref.o \
		tests/host/hal/hal_com_gpio_api_l1_ref.c
endif
ifneq ($(HAL_COM_L1_BTC_WL_PORT),)
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_btc_port_l1_ref.o \
		tests/host/hal/hal_com_btc_port_l1_ref.c
endif
ifneq ($(_rust_cfg_tx_aclt_set_l1),)
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_tx_aclt_set_l1_ref.o \
		tests/host/hal/hal_com_tx_aclt_set_l1_ref.c
endif
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_rcr_l1_ref.o \
		tests/host/hal/hal_com_rcr_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_tsf_l1_ref.o \
		tests/host/hal/hal_com_tsf_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_fw_media_status_l1_ref.o \
		tests/host/hal/hal_com_fw_media_status_l1_ref.c
ifneq ($(_rust_cfg_hal_com_halmac_identity_l1),)
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_halmac_identity_l1_ref.o \
		tests/host/hal/hal_com_halmac_identity_l1_ref.c
endif
ifneq ($(_rust_cfg_hal_com_msr_l1),)
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_com_msr_l1_ref.o \
		tests/host/hal/hal_com_msr_l1_ref.c
endif
	ld -r -o tests/host/hal/hal_com_c_ref.o \
		tests/host/hal/hal_hw_rate_c_ref.o tests/host/hal/hal_rsvd_page_c_ref.o \
		tests/host/hal/hal_dump_chip_info_c_ref.o tests/host/hal/hal_mrate_to_hw_rate_c_ref.o \
		tests/host/hal/hal_set_brate_cfg_c_ref.o tests/host/hal/hal_is_legal_channel_c_ref.o \
		tests/host/hal/hal_mapping_out_pipe_c_ref.o \
		tests/host/hal/hal_mgntframe_raid_c_ref.o \
		tests/host/hal/hal_update_sta_wset_mimo_c_ref.o \
		tests/host/hal/hal_update_sta_smps_rate_c_ref.o \
		tests/host/hal/hal_com_update_sta_ra_info_c_ref.o \
		tests/host/hal/hal_hdata_rate_c_ref.o \
		tests/host/hal/hal_dump_fw_info_l1_ref.o \
		tests/host/hal/hal_dump_tx_aclt_force_val_l1_ref.o \
		tests/host/hal/hal_dump_tx_aclt_confs_l1_ref.o \
		tests/host/hal/hal_dump_hal_spec_l1_ref.o \
		tests/host/hal/hal_dump_tx_fifo_l1_ref.o \
		tests/host/hal/hal_com_get_rsvd_page_l1_ref.o \
		tests/host/hal/hal_com_c2h_evt_l1_ref.o \
		tests/host/hal/hal_com_get_port_defaults_l1_ref.o \
		tests/host/hal/hal_com_hw_port_ctrl_l1_ref.o \
		tests/host/hal/hal_com_c2h_iqk_offload_l1_ref.o \
		tests/host/hal/hal_com_c2h_debug_leaf_l1_ref.o \
		tests/host/hal/hal_com_reqtxrpt_mi_mac_l1_ref.o \
		tests/host/hal/hal_com_sec_cam_rw_l1_ref.o \
		tests/host/hal/hal_com_customer_str_l1_ref.o \
		$(HAL_COM_L1_REQ_PER_RPT) \
		$(HAL_COM_L1_DFT_PORT) \
		$(HAL_COM_L1_PS_RSVD) \
		$(HAL_COM_L1_MBID_CAM_REF) \
		$(HAL_COM_L1_GPIO_WAKEUP_REF) \
		$(if $(_rust_cfg_gpio_wakeup_l1),tests/host/hal/hal_com_gpio_pin_l1_ref.o,) \
		$(HAL_COM_L1_GPIO_API_REF) \
		$(HAL_COM_L1_BTC_WL_PORT) \
		$(HAL_COM_L1_TSF_RESET_REF) \
		$(HAL_COM_L1_P2P_PS_REF) \
		$(HAL_COM_L1_FW_AOAC_RSVD_REF) \
		$(HAL_COM_L1_FW_DBG_H2C_REF) \
		$(HAL_COM_L1_BF_REF) \
		$(HAL_COM_L1_TX_ACLT_SET_REF) \
		$(HAL_COM_L1_RCR_REF) \
		$(HAL_COM_L1_TSF_IFACE_REF) \
		$(HAL_COM_L1_HALMAC_IDENTITY_REF) \
		$(HAL_COM_L1_MSR_REF) \
		tests/host/hal/hal_com_fw_media_status_l1_ref.o

rust-check-symbols-hal-com: rust-objects-hal-com
	$(MAKE) CONFIG_GPIO_WAKEUP=y CONFIG_GPIO_API=y CONFIG_TSF_RESET_OFFLOAD=y rust-objects-hal-com-c
	$(MAKE) rust-check-symbols OLD=tests/host/hal/hal_com_c_ref.o NEW=rust/hal_com.o \
		ALLOWLIST=docs/rust-migration/scripts/hal_com.allow ALLOW_VACUOUS=1
	$(MAKE) rust-check-symbols-hal-com-ps-rsvd
	$(MAKE) rust-check-symbols-hal-com-p2p-ps
	$(MAKE) rust-check-symbols-hal-com-fw-dbg-h2c
	$(MAKE) rust-check-symbols-hal-com-bf
# W4-151: L1 with CONFIG_BEAMFORMING (hal_com_bf Rust module in hal_com.o).
rust-objects-hal-com-bf-l1:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-hal-com-bf-l1"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) CONFIG_GPIO_WAKEUP=y CONFIG_GPIO_API=y \
		CONFIG_TSF_RESET_OFFLOAD=y -C $(KSRC) M=$(shell pwd) rust/hal_com.o
rust-check-symbols-hal-com-bf: rust-objects-hal-com-bf-l1
	$(MAKE) CONFIG_GPIO_WAKEUP=y CONFIG_GPIO_API=y CONFIG_TSF_RESET_OFFLOAD=y \
		rust-objects-hal-com-c
	$(MAKE) rust-check-symbols OLD=tests/host/hal/hal_com_c_ref.o NEW=rust/hal_com.o \
		ALLOWLIST=docs/rust-migration/scripts/hal_com.allow ALLOW_VACUOUS=1
# W4-146: L1 with CONFIG_FW_MULTI_PORT_SUPPORT (concurrent 8822B).
rust-check-symbols-hal-com-ps-rsvd: rust-objects-hal-com-ps-rsvd-l1
	$(MAKE) CONFIG_GPIO_WAKEUP=y CONFIG_GPIO_API=y CONFIG_TSF_RESET_OFFLOAD=y \
		USER_EXTRA_CFLAGS='$(_hal_com_l1_multi_port_cflags)' rust-objects-hal-com-c
	$(MAKE) rust-check-symbols OLD=tests/host/hal/hal_com_c_ref.o NEW=rust/hal_com.o \
		ALLOWLIST=docs/rust-migration/scripts/hal_com_ps_rsvd_l1.allow ALLOW_VACUOUS=1
# W4-147: L1 with CONFIG_P2P_PS (8822B stock profile).
_hal_com_l1_p2p_ps_cflags := -DCONFIG_P2P_PS
rust-objects-hal-com-p2p-ps-l1:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-hal-com-p2p-ps-l1"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) CONFIG_GPIO_WAKEUP=y CONFIG_GPIO_API=y CONFIG_TSF_RESET_OFFLOAD=y \
		USER_EXTRA_CFLAGS='$(_hal_com_l1_p2p_ps_cflags)' \
		-C $(KSRC) M=$(shell pwd) rust/hal_com.o
rust-check-symbols-hal-com-p2p-ps: rust-objects-hal-com-p2p-ps-l1
	$(MAKE) CONFIG_GPIO_WAKEUP=y CONFIG_GPIO_API=y CONFIG_TSF_RESET_OFFLOAD=y \
		USER_EXTRA_CFLAGS='$(_hal_com_l1_p2p_ps_cflags)' rust-objects-hal-com-c
	$(MAKE) rust-check-symbols OLD=tests/host/hal/hal_com_c_ref.o NEW=rust/hal_com.o \
		ALLOWLIST=docs/rust-migration/scripts/hal_com_p2p_ps_l1.allow ALLOW_VACUOUS=1

# W4-148: L1 when DBG_FW_DEBUG_MSG_PKT is enabled.
rust-objects-hal-com-fw-dbg-h2c-l1:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-hal-com-fw-dbg-h2c-l1"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) \
		CONFIG_GPIO_WAKEUP=y CONFIG_GPIO_API=y CONFIG_TSF_RESET_OFFLOAD=y \
		USER_EXTRA_CFLAGS=-DDBG_FW_DEBUG_MSG_PKT rust/hal_com.o
rust-check-symbols-hal-com-fw-dbg-h2c: rust-objects-hal-com-c rust-objects-hal-com-fw-dbg-h2c-l1
	$(MAKE) CONFIG_GPIO_WAKEUP=y CONFIG_GPIO_API=y CONFIG_TSF_RESET_OFFLOAD=y \
		USER_EXTRA_CFLAGS=-DDBG_FW_DEBUG_MSG_PKT rust-objects-hal-com-c
	$(MAKE) rust-check-symbols OLD=tests/host/hal/hal_com_c_ref.o NEW=rust/hal_com.o \
		ALLOWLIST=docs/rust-migration/scripts/hal_com.allow ALLOW_VACUOUS=1

# W4-10: HALMAC network/beacon ctrl mappers vs rust/hal_halmac.o.
rust-objects-hal-halmac:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-hal-halmac"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/hal_halmac.o
rust-objects-hal-halmac-c:
	@mkdir -p tests/host/hal
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/hal/hal_halmac_enum_mappers_c_ref.o \
		tests/host/hal/hal_halmac_enum_mappers_c_oracle.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		$(if $(filter y,$(CONFIG_USB_HCI)),-DCONFIG_USB_HCI,) \
		$(if $(filter -DCONFIG_SUPPORT_TRX_SHARED,$(ccflags-y) $(USER_EXTRA_CFLAGS) $(EXTRA_CFLAGS)),-DCONFIG_SUPPORT_TRX_SHARED,) \
		-o tests/host/hal/hal_halmac_l1_ref.o tests/host/hal/hal_halmac_l1_ref.c
	ld -r -o tests/host/hal/hal_halmac_c_ref.o \
		tests/host/hal/hal_halmac_enum_mappers_c_ref.o tests/host/hal/hal_halmac_l1_ref.o
rust-check-symbols-hal-halmac: rust-objects-hal-halmac-c rust-objects-hal-halmac
	$(MAKE) rust-check-symbols OLD=tests/host/hal/hal_halmac_c_ref.o NEW=rust/hal_halmac.o \
		ALLOWLIST=docs/rust-migration/scripts/hal_halmac.allow ALLOW_VACUOUS=1

# W4-07: host C oracle (dump_hal_trx_mode) vs rust/hal_intf.o.
rust-objects-hal-intf:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-hal-intf"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/hal_intf.o
rust-objects-hal-intf-c:
	@mkdir -p tests/host/hal
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_intf_trx_l1_ref.o tests/host/hal/hal_intf_trx_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_intf_rf_nss_l1_ref.o tests/host/hal/hal_intf_rf_nss_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I tests/host/include \
		-o tests/host/hal/hal_intf_chip_odm_l1_ref.o tests/host/hal/hal_intf_chip_odm_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_intf_chip_info_l1_ref.o tests/host/hal/hal_intf_chip_info_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_intf_chip_version_defaults_l1_ref.o \
		tests/host/hal/hal_intf_chip_version_defaults_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_intf_data_init_l1_ref.o \
		tests/host/hal/hal_intf_data_init_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_intf_data_teardown_l1_ref.o \
		tests/host/hal/hal_intf_data_teardown_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_intf_dm_l1_ref.o \
		tests/host/hal/hal_intf_dm_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_intf_chip_rftype_l1_ref.o \
		tests/host/hal/hal_intf_chip_rftype_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_intf_rfpath_l1_ref.o \
		tests/host/hal/hal_intf_rfpath_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_intf_power_l1_ref.o \
		tests/host/hal/hal_intf_power_l1_ref.c
	$(CC) $(EXTRA_CFLAGS) -DCONFIG_RTW_SW_LED -c \
		-o tests/host/hal/hal_intf_sw_led_l1_ref.o \
		tests/host/hal/hal_intf_sw_led_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_intf_init_opmode_l1_ref.o \
		tests/host/hal/hal_intf_init_opmode_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_intf_trxnss_l1_ref.o \
		tests/host/hal/hal_intf_trxnss_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_intf_interrupt_ips_l1_ref.o \
		tests/host/hal/hal_intf_interrupt_ips_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_intf_fw_dl_l1_ref.o \
		tests/host/hal/hal_intf_fw_dl_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_intf_inirp_l1_ref.o \
		tests/host/hal/hal_intf_inirp_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_intf_hwreg_dispatch_l1_ref.o \
		tests/host/hal/hal_intf_hwreg_dispatch_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_intf_sreset_dispatch_l1_ref.o \
		tests/host/hal/hal_intf_sreset_dispatch_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_intf_hal_deinit_l1_ref.o \
		tests/host/hal/hal_intf_hal_deinit_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 -DRTW_HALMAC \
		-o tests/host/hal/hal_intf_fw_mem_clear_int_l1_ref.o \
		tests/host/hal/hal_intf_fw_mem_clear_int_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_intf_iface_init_l1_ref.o \
		tests/host/hal/hal_intf_iface_init_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_intf_hal_init_l1_ref.o \
		tests/host/hal/hal_intf_hal_init_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_intf_bb_rf_reg_l1_ref.o \
		tests/host/hal/hal_intf_bb_rf_reg_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_intf_xmit_recv_thread_l1_ref.o \
		tests/host/hal/hal_intf_xmit_recv_thread_l1_ref.c
	ld -r -o tests/host/hal/hal_intf_l1_ref.o \
		tests/host/hal/hal_intf_trx_l1_ref.o tests/host/hal/hal_intf_rf_nss_l1_ref.o \
		tests/host/hal/hal_intf_chip_odm_l1_ref.o tests/host/hal/hal_intf_chip_info_l1_ref.o \
		tests/host/hal/hal_intf_chip_version_defaults_l1_ref.o \
		tests/host/hal/hal_intf_data_init_l1_ref.o \
		tests/host/hal/hal_intf_data_teardown_l1_ref.o \
		tests/host/hal/hal_intf_dm_l1_ref.o \
		tests/host/hal/hal_intf_chip_rftype_l1_ref.o \
		tests/host/hal/hal_intf_rfpath_l1_ref.o \
		tests/host/hal/hal_intf_power_l1_ref.o \
		tests/host/hal/hal_intf_sw_led_l1_ref.o \
		tests/host/hal/hal_intf_init_opmode_l1_ref.o \
		tests/host/hal/hal_intf_trxnss_l1_ref.o \
		tests/host/hal/hal_intf_interrupt_ips_l1_ref.o \
		tests/host/hal/hal_intf_fw_dl_l1_ref.o \
		tests/host/hal/hal_intf_inirp_l1_ref.o \
		tests/host/hal/hal_intf_hwreg_dispatch_l1_ref.o \
		tests/host/hal/hal_intf_sreset_dispatch_l1_ref.o \
		tests/host/hal/hal_intf_hal_deinit_l1_ref.o \
		tests/host/hal/hal_intf_fw_mem_clear_int_l1_ref.o \
		tests/host/hal/hal_intf_iface_init_l1_ref.o \
		tests/host/hal/hal_intf_hal_init_l1_ref.o \
		tests/host/hal/hal_intf_bb_rf_reg_l1_ref.o \
		tests/host/hal/hal_intf_xmit_recv_thread_l1_ref.o
rust-check-symbols-hal-intf: rust-objects-hal-intf-c rust-objects-hal-intf
	$(MAKE) rust-check-symbols OLD=tests/host/hal/hal_intf_l1_ref.o NEW=rust/hal_intf.o \
		ALLOWLIST=docs/rust-migration/scripts/hal_intf.allow ALLOW_VACUOUS=1

# W4-78: IOL + xmit/recv thread dispatch (off in default autoconf — build both sides with flags).
HAL_INTF_THREAD_IOL_CFLAGS := -DCONFIG_IOL -DCONFIG_XMIT_THREAD_MODE -DCONFIG_RECV_THREAD_MODE
HAL_INTF_THREAD_IOL_RUSTFLAGS := --cfg config_iol --cfg config_xmit_thread_mode --cfg config_recv_thread_mode
rust-objects-hal-intf-thread-iol:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-hal-intf-thread-iol"; exit 1; }
	rm -f rust/hal_intf.o rust/.hal_intf.o.cmd
	$(MAKE) $(KBUILD_OPTS) ccflags-y+="$(HAL_INTF_THREAD_IOL_CFLAGS)" \
		rustflags-y+="$(HAL_INTF_THREAD_IOL_RUSTFLAGS)" \
		-C $(KSRC) M=$(shell pwd) rust/hal_intf.o
rust-objects-hal-intf-thread-iol-c:
	@mkdir -p tests/host/hal
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 $(HAL_INTF_THREAD_IOL_CFLAGS) \
		-o tests/host/hal/hal_intf_thread_iol_l1_ref.o \
		tests/host/hal/hal_intf_thread_iol_l1_ref.c
rust-check-symbols-hal-intf-thread-iol: rust-objects-hal-intf-thread-iol-c rust-objects-hal-intf-thread-iol
	$(MAKE) rust-check-symbols OLD=tests/host/hal/hal_intf_thread_iol_l1_ref.o \
		NEW=rust/hal_intf.o

# W4-87: L1 harness only — default module builds already get config_rtw_mgmt_queue
# from drv_conf.h via rustflags-y above and T21 rust/generated_cfgs.
HAL_INTF_XMIT_DISPATCH_CFLAGS := -DCONFIG_RTW_MGMT_QUEUE
HAL_INTF_XMIT_DISPATCH_RUSTFLAGS := --cfg config_rtw_mgmt_queue
rust-objects-hal-intf-xmit-dispatch:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-hal-intf-xmit-dispatch"; exit 1; }
	rm -f rust/hal_intf.o rust/.hal_intf.o.cmd
	$(MAKE) $(KBUILD_OPTS) ccflags-y+="$(HAL_INTF_XMIT_DISPATCH_CFLAGS)" \
		rustflags-y+="$(HAL_INTF_XMIT_DISPATCH_RUSTFLAGS)" \
		-C $(KSRC) M=$(shell pwd) rust/hal_intf.o
rust-objects-hal-intf-xmit-dispatch-c:
	@mkdir -p tests/host/hal
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 $(HAL_INTF_XMIT_DISPATCH_CFLAGS) \
		-o tests/host/hal/hal_intf_xmit_dispatch_l1_ref.o \
		tests/host/hal/hal_intf_xmit_dispatch_l1_ref.c
rust-check-symbols-hal-intf-xmit-dispatch: rust-objects-hal-intf-xmit-dispatch-c rust-objects-hal-intf-xmit-dispatch
	$(MAKE) rust-check-symbols OLD=tests/host/hal/hal_intf_xmit_dispatch_l1_ref.o \
		NEW=rust/hal_intf.o

# W4-09: host C oracle (PHY_CalculateBitShift) vs rust/hal_phy.o.
rust-objects-hal-phy:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-hal-phy"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/hal_phy.o
rust-objects-hal-phy-c:
	@mkdir -p tests/host/hal
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_phy_bit_shift_l1_ref.o \
		tests/host/hal/hal_phy_bit_shift_c_oracle.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-DHOST_HAL_PHY_RF_SHADOW_L1_REF \
		-o tests/host/hal/hal_phy_rf_shadow_l1_ref.o \
		tests/host/hal/hal_phy_rf_shadow_c_oracle.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I tests/host/include \
		-o tests/host/hal/hal_phy_rf_max_reg_l1_ref.o \
		tests/host/hal/hal_phy_rf_max_reg_c_oracle.c
	ld -r -o tests/host/hal/hal_phy_l1_ref.o \
		tests/host/hal/hal_phy_bit_shift_l1_ref.o \
		tests/host/hal/hal_phy_rf_shadow_l1_ref.o \
		tests/host/hal/hal_phy_rf_max_reg_l1_ref.o
rust-check-symbols-hal-phy: rust-objects-hal-phy-c rust-objects-hal-phy
	$(MAKE) rust-check-symbols OLD=tests/host/hal/hal_phy_l1_ref.o NEW=rust/hal_phy.o \
		ALLOWLIST=docs/rust-migration/scripts/hal_phy.allow ALLOW_VACUOUS=1

# W4-25: usb_set_intf_ops vs rust/hal_usb.o.
rust-objects-hal-usb:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-hal-usb"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/hal_usb.o
rust-objects-hal-usb-c:
	@mkdir -p tests/host/hal
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_usb_set_intf_ops_l1_ref.o \
		tests/host/hal/hal_usb_set_intf_ops_c_oracle.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 -DCONFIG_RTL8710B \
		-o tests/host/hal/hal_usb_vendor_wvalue_l1_ref.o \
		tests/host/hal/hal_usb_vendor_wvalue_c_oracle.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_usb_sync_read_l1_ref.o \
		tests/host/hal/hal_usb_sync_read_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_usb_sync_write_l1_ref.o \
		tests/host/hal/hal_usb_sync_write_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_usb_free_recv_priv_l1_ref.o \
		tests/host/hal/hal_usb_free_recv_priv_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_usb_init_recv_priv_l1_ref.o \
		tests/host/hal/hal_usb_init_recv_priv_l1_ref.c
	ld -r -o tests/host/hal/hal_usb_l1_ref.o \
		tests/host/hal/hal_usb_set_intf_ops_l1_ref.o \
		tests/host/hal/hal_usb_vendor_wvalue_l1_ref.o \
		tests/host/hal/hal_usb_sync_read_l1_ref.o \
		tests/host/hal/hal_usb_sync_write_l1_ref.o \
		tests/host/hal/hal_usb_free_recv_priv_l1_ref.o \
		tests/host/hal/hal_usb_init_recv_priv_l1_ref.o
rust-check-symbols-hal-usb: rust-objects-hal-usb-c rust-objects-hal-usb
	$(MAKE) rust-check-symbols OLD=tests/host/hal/hal_usb_l1_ref.o NEW=rust/hal_usb.o \
		ALLOWLIST=docs/rust-migration/scripts/hal_usb.allow ALLOW_VACUOUS=1

ifneq ($(_rust_cfg_support_dynamic_txpwr),)
rust-objects-hal-dm-c-dyntxpwr:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-DCONFIG_SUPPORT_DYNAMIC_TXPWR -DCONFIG_RTL8822B \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/hal/hal_dm_dyntxpwr_l1_ref.o \
		tests/host/hal/hal_dm_dyntxpwr_c_oracle.c
else
rust-objects-hal-dm-c-dyntxpwr:
	@:
endif

# W4-29: rtw_rust_hal_dm_kbuild_probe vs rust/hal_dm.o.
rust-objects-hal-dm:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-hal-dm"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/hal_dm.o
rust-objects-hal-dm-c:
	@mkdir -p tests/host/hal
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/hal/hal_dm_board_type_l1_ref.o \
		tests/host/hal/hal_dm_board_type_c_oracle.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_dm_dump_sta_l1_ref.o \
		tests/host/hal/hal_dm_dump_sta_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_dm_dump_sta_traffic_l1_ref.o \
		tests/host/hal/hal_dm_dump_sta_traffic_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/hal/hal_dm_odm_endian_hooks_l1_ref.o \
		tests/host/hal/hal_dm_odm_endian_hooks_c_oracle.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/hal/hal_dm_odm_iface_l1_ref.o \
		tests/host/hal/hal_dm_odm_iface_c_oracle.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_dm_fw_offload_caps_l1_ref.o \
		tests/host/hal/hal_dm_fw_offload_caps_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_dm_init_odm_mid_l1_ref.o \
		tests/host/hal/hal_dm_init_odm_mid_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_dm_init_odm_cominfo_tail_l1_ref.o \
		tests/host/hal/hal_dm_init_odm_cominfo_tail_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/include \
		-o tests/host/hal/hal_dm_phydm_ops_l1_ref.o \
		tests/host/hal/hal_dm_phydm_ops_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/hal/hal_dm_phydm_igi_iqk_l1_ref.o \
		tests/host/hal/hal_dm_phydm_igi_iqk_c_oracle.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -DRTL8822B_SUPPORT=1 \
		-o tests/host/hal/hal_dm_phydm_iqk_lck_l1_ref.o \
		tests/host/hal/hal_dm_phydm_iqk_lck_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_dm_phydm_cal_trigger_l1_ref.o \
		tests/host/hal/hal_dm_phydm_cal_trigger_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/hal/hal_dm_min_rssi_phy_cnt_l1_ref.o \
		tests/host/hal/hal_dm_min_rssi_phy_cnt_c_oracle.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/hal/hal_dm_set_odm_var_core_l1_ref.o \
		tests/host/hal/hal_dm_set_odm_var_core_c_oracle.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-DCONFIG_ANTENNA_DIVERSITY \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/hal/hal_dm_get_odm_var_l1_ref.o \
		tests/host/hal/hal_dm_get_odm_var_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_dm_phydm_rrsr_l1_ref.o \
		tests/host/hal/hal_dm_phydm_rrsr_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_dm_phydm_crystal_cap_l1_ref.o \
		tests/host/hal/hal_dm_phydm_crystal_cap_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_dm_phydm_iqk_trigger_dbg_l1_ref.o \
		tests/host/hal/hal_dm_phydm_iqk_trigger_dbg_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_dm_phydm_ra_registed_l1_ref.o \
		tests/host/hal/hal_dm_phydm_ra_registed_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_dm_cfg_phy_para_l1_ref.o \
		tests/host/hal/hal_dm_cfg_phy_para_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-DCONFIG_DYNAMIC_SOML \
		-o tests/host/hal/hal_dm_dyn_soml_l1_ref.o \
		tests/host/hal/hal_dm_dyn_soml_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_dm_phydm_read_efuse_trim_l1_ref.o \
		tests/host/hal/hal_dm_phydm_read_efuse_trim_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_dm_runtime_trx_path_l1_ref.o \
		tests/host/hal/hal_dm_runtime_trx_path_l1_ref.c
ifneq ($(_rust_cfg_ctrl_txss_by_tp),)
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-DCONFIG_CTRL_TXSS_BY_TP \
		-o tests/host/hal/hal_dm_phydm_trx_cfg_l1_ref.o \
		tests/host/hal/hal_dm_phydm_trx_cfg_l1_ref.c
endif
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_dm_halmac_dm_leaf_l1_ref.o \
		tests/host/hal/hal_dm_halmac_dm_leaf_l1_ref.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-o tests/host/hal/hal_dm_phydm_init_l1_ref.o \
		tests/host/hal/hal_dm_phydm_init_l1_ref.c
	$(MAKE) rust-objects-hal-dm-c-dyntxpwr
	ld -r -o tests/host/hal/hal_dm_l1_ref.o \
		tests/host/hal/hal_dm_board_type_l1_ref.o \
		tests/host/hal/hal_dm_dump_sta_l1_ref.o \
		tests/host/hal/hal_dm_dump_sta_traffic_l1_ref.o \
		tests/host/hal/hal_dm_odm_endian_hooks_l1_ref.o \
		tests/host/hal/hal_dm_odm_iface_l1_ref.o \
		tests/host/hal/hal_dm_fw_offload_caps_l1_ref.o \
		tests/host/hal/hal_dm_init_odm_mid_l1_ref.o \
		tests/host/hal/hal_dm_init_odm_cominfo_tail_l1_ref.o \
		tests/host/hal/hal_dm_phydm_ops_l1_ref.o \
		tests/host/hal/hal_dm_phydm_igi_iqk_l1_ref.o \
		tests/host/hal/hal_dm_phydm_iqk_lck_l1_ref.o \
		tests/host/hal/hal_dm_phydm_cal_trigger_l1_ref.o \
		tests/host/hal/hal_dm_min_rssi_phy_cnt_l1_ref.o \
		tests/host/hal/hal_dm_set_odm_var_core_l1_ref.o \
		tests/host/hal/hal_dm_get_odm_var_l1_ref.o \
		tests/host/hal/hal_dm_phydm_rrsr_l1_ref.o \
		tests/host/hal/hal_dm_phydm_crystal_cap_l1_ref.o \
		tests/host/hal/hal_dm_phydm_iqk_trigger_dbg_l1_ref.o \
		tests/host/hal/hal_dm_phydm_ra_registed_l1_ref.o \
		tests/host/hal/hal_dm_cfg_phy_para_l1_ref.o \
		$(HAL_DM_L1_DYN_SOML_REF) \
		tests/host/hal/hal_dm_phydm_read_efuse_trim_l1_ref.o \
		tests/host/hal/hal_dm_runtime_trx_path_l1_ref.o \
		$(HAL_DM_L1_DYNTPWR_REF) \
		$(HAL_DM_L1_TRX_CFG_REF) \
		tests/host/hal/hal_dm_halmac_dm_leaf_l1_ref.o \
		tests/host/hal/hal_dm_phydm_init_l1_ref.o
rust-check-symbols-hal-dm: rust-objects-hal-dm-c rust-objects-hal-dm
	$(MAKE) rust-check-symbols OLD=tests/host/hal/hal_dm_l1_ref.o NEW=rust/hal_dm.o \
		ALLOWLIST=docs/rust-migration/scripts/hal_dm.allow ALLOW_VACUOUS=1

# W4-106: dbg RF cal test wrappers — L1 under CONFIG_DBG_RF_CAL.
rust-objects-hal-dm-dbg-rf-cal:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-hal-dm-dbg-rf-cal"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) USER_EXTRA_CFLAGS=-DCONFIG_DBG_RF_CAL \
		RUSTFLAGS="--cfg config_dbg_rf_cal" -C $(KSRC) M=$(shell pwd) rust/hal_dm.o
rust-objects-hal-dm-dbg-rf-cal-c:
	@mkdir -p tests/host/hal
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-DCONFIG_DBG_RF_CAL \
		-o tests/host/hal/hal_dm_dbg_rf_cal_test_l1_ref.o \
		tests/host/hal/hal_dm_dbg_rf_cal_test_l1_ref.c
	ld -r -o tests/host/hal/hal_dm_dbg_rf_cal_l1_ref.o \
		tests/host/hal/hal_dm_dbg_rf_cal_test_l1_ref.o
rust-check-symbols-hal-dm-dbg-rf-cal: rust-objects-hal-dm-dbg-rf-cal-c rust-objects-hal-dm-dbg-rf-cal
	$(MAKE) rust-check-symbols OLD=tests/host/hal/hal_dm_dbg_rf_cal_l1_ref.o NEW=rust/hal_dm.o \
		ALLOWLIST=docs/rust-migration/scripts/hal_dm_dbg_rf_cal_test.allow

# W3-130: host C oracle (debug version/log leaf) vs rust/rtw_debug.o.
rust-objects-rtw-debug:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_debug.o
rust-objects-rtw-debug-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -I$(shell pwd)/include \
		-DHOST_RTW_DEBUG_VERSION_LOG_TEST \
		-o tests/host/debug/debug_version_log_leaf.o core/rtw_debug.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_version_log_shim.o \
		tests/host/debug/host_rtw_debug_version_log_shim.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_test_hooks_leaf.o \
		tests/host/debug/rtw_debug_test_hooks_c_leaf.c
	ld -r -o tests/host/debug/debug_version_log_c_ref.o \
		tests/host/debug/debug_version_log_leaf.o \
		tests/host/debug/debug_version_log_shim.o \
		tests/host/debug/debug_test_hooks_leaf.o
rust-check-symbols-rtw-debug: rust-objects-rtw-debug-c rust-objects-rtw-debug
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_version_log_c_ref.o NEW=rust/rtw_debug.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug.allow ALLOW_VACUOUS=1

rust-objects-rtw-debug-sec-cam:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-sec-cam"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_debug_sec_cam.o
rust-objects-rtw-debug-sec-cam-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_sec_cam_ent_c_ref_leaf.o \
		tests/host/debug/debug_sec_cam_ent_c_oracle.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_sec_cam_ent_c_ref_shim.o \
		tests/host/debug/host_rtw_debug_sec_cam_security_shim.c
	ld -r -o tests/host/debug/debug_sec_cam_c_ref.o \
		tests/host/debug/debug_sec_cam_ent_c_ref_leaf.o \
		tests/host/debug/debug_sec_cam_ent_c_ref_shim.o
rust-check-symbols-rtw-debug-sec-cam: rust-objects-rtw-debug-sec-cam-c rust-objects-rtw-debug-sec-cam
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_sec_cam_c_ref.o NEW=rust/rtw_debug_sec_cam.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_sec_cam.allow ALLOW_VACUOUS=1

# W3-134: host C oracle (tx/rx debug dump leaves) vs rust/rtw_debug_tx_rx_dumps.o.
rust-objects-rtw-debug-tx-rx:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-tx-rx"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_debug_tx_rx_dumps.o
rust-objects-rtw-debug-tx-rx-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_tx_rx_dumps_c_ref.o \
		tests/host/debug/host_rtw_debug_tx_rx_dumps_shim.c
rust-check-symbols-rtw-debug-tx-rx: rust-objects-rtw-debug-tx-rx-c rust-objects-rtw-debug-tx-rx
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_tx_rx_dumps_c_ref.o NEW=rust/rtw_debug_tx_rx_dumps.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_tx_rx.allow ALLOW_VACUOUS=1

rust-objects-rtw-debug-reg-dump:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-reg-dump"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_debug_reg_dump.o
rust-objects-rtw-debug-reg-dump-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-DCONFIG_RTL8822B \
		-o tests/host/debug/debug_reg_dump_c_ref.o \
		tests/host/debug/debug_reg_dump_c_oracle.c
rust-check-symbols-rtw-debug-reg-dump: rust-objects-rtw-debug-reg-dump-c rust-objects-rtw-debug-reg-dump
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_reg_dump_c_ref.o NEW=rust/rtw_debug_reg_dump.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_reg_dump.allow ALLOW_VACUOUS=1

# W3-170: host C oracle vs rust/rtw_debug_regsty.o (regsty RX AMPDU limit dump).
rust-objects-rtw-debug-regsty:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-regsty"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_debug_regsty.o
rust-objects-rtw-debug-regsty-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_regsty_rx_ampdu_c_ref.o \
		tests/host/debug/debug_regsty_rx_ampdu_c_oracle.c
rust-check-symbols-rtw-debug-regsty: rust-objects-rtw-debug-regsty-c rust-objects-rtw-debug-regsty
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_regsty_rx_ampdu_c_ref.o NEW=rust/rtw_debug_regsty.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_regsty.allow ALLOW_VACUOUS=1

# W3-144: host C stub vs rust/rtw_debug_adapters_status.o (dump_adapters_status).
rust-objects-rtw-debug-adapters-status:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-adapters-status"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_debug_adapters_status.o
rust-objects-rtw-debug-adapters-status-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_adapters_status_c_ref.o \
		tests/host/debug/host_rtw_debug_adapters_status_shim.c
rust-check-symbols-rtw-debug-adapters-status: rust-objects-rtw-debug-adapters-status-c rust-objects-rtw-debug-adapters-status
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_adapters_status_c_ref.o NEW=rust/rtw_debug_adapters_status.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_adapters_status.allow ALLOW_VACUOUS=1

# W3-145: host C stub vs rust/rtw_debug_proc.o (proc mlme/rf leaf getters).
rust-objects-rtw-debug-proc:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_debug_proc.o
rust-objects-rtw-debug-proc-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_mlme_leaf_c_ref.o \
		tests/host/debug/host_rtw_debug_proc_mlme_leaf_shim.c
rust-check-symbols-rtw-debug-proc: rust-objects-rtw-debug-proc-c rust-objects-rtw-debug-proc
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_mlme_leaf_c_ref.o NEW=rust/rtw_debug_proc.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc.allow ALLOW_VACUOUS=1

# W3-155: proc rson_data get/set (CONFIG_RTW_REPEATER_SON=y).
rust-objects-rtw-debug-proc-rson:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-rson"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) CONFIG_RTW_REPEATER_SON=y rust/rtw_debug_proc.o
rust-objects-rtw-debug-proc-rson-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_rson_c_ref.o \
		tests/host/debug/host_rtw_debug_proc_rson_shim.c
rust-check-symbols-rtw-debug-proc-rson: rust-objects-rtw-debug-proc-rson-c rust-objects-rtw-debug-proc-rson
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_rson_c_ref.o NEW=rust/rtw_debug_proc.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_rson.allow ALLOW_VACUOUS=1

# W3-158: host C stub vs rust/rtw_debug_proc_ap.o (proc ap_info + infra_ap getters).
rust-objects-rtw-debug-proc-ap:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-ap"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) USER_EXTRA_CFLAGS=-DROKU_PRIVATE rust/rtw_debug_proc_ap.o
rust-objects-rtw-debug-proc-ap-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_ap_c_ref.o \
		tests/host/debug/host_rtw_debug_proc_ap_shim.c
rust-check-symbols-rtw-debug-proc-ap: rust-objects-rtw-debug-proc-ap-c rust-objects-rtw-debug-proc-ap
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_ap_c_ref.o NEW=rust/rtw_debug_proc_ap.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_ap.allow ALLOW_VACUOUS=1

# W3-159: host C stub vs rust/rtw_debug_proc_trx.o (proc trx_info get/reset).
rust-objects-rtw-debug-proc-trx:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-trx"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_debug_proc_trx.o
rust-objects-rtw-debug-proc-trx-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_trx_c_ref.o \
		tests/host/debug/host_rtw_debug_proc_trx_shim.c
rust-check-symbols-rtw-debug-proc-trx: rust-objects-rtw-debug-proc-trx-c rust-objects-rtw-debug-proc-trx
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_trx_c_ref.o NEW=rust/rtw_debug_proc_trx.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_trx.allow ALLOW_VACUOUS=1

# W3-160: host C stub vs rust/rtw_debug_proc_rate.o (proc rate_ctl leaf getters/setters).
rust-objects-rtw-debug-proc-rate:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-rate"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_debug_proc_rate.o
rust-objects-rtw-debug-proc-rate-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_rate_c_ref.o \
		tests/host/debug/host_rtw_debug_proc_rate_shim.c
rust-check-symbols-rtw-debug-proc-rate: rust-objects-rtw-debug-proc-rate-c rust-objects-rtw-debug-proc-rate
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_rate_c_ref.o NEW=rust/rtw_debug_proc_rate.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_rate.allow ALLOW_VACUOUS=1

# W3-162: host C stub vs rust/rtw_debug_proc_rx_cnt.o (proc dump_rx_cnt_mode get/set).
rust-objects-rtw-debug-proc-rx-cnt:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-rx-cnt"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) USER_EXTRA_CFLAGS=-DDBG_RX_COUNTER_DUMP rust/rtw_debug_proc_rx_cnt.o
rust-objects-rtw-debug-proc-rx-cnt-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_rx_cnt_c_ref.o \
		tests/host/debug/host_rtw_debug_proc_rx_cnt_shim.c
rust-check-symbols-rtw-debug-proc-rx-cnt: rust-objects-rtw-debug-proc-rx-cnt-c rust-objects-rtw-debug-proc-rx-cnt
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_rx_cnt_c_ref.o NEW=rust/rtw_debug_proc_rx_cnt.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_rx_cnt.allow ALLOW_VACUOUS=1

# W3-163: host C stub vs rust/rtw_debug_proc_ps.o (proc ps_dbg_info get/set).
rust-objects-rtw-debug-proc-ps:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-ps"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_debug_proc_ps.o
rust-objects-rtw-debug-proc-ps-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_ps_c_ref.o \
		tests/host/debug/host_rtw_debug_proc_ps_shim.c
rust-check-symbols-rtw-debug-proc-ps: rust-objects-rtw-debug-proc-ps-c rust-objects-rtw-debug-proc-ps
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_ps_c_ref.o NEW=rust/rtw_debug_proc_ps.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_ps.allow ALLOW_VACUOUS=1

# W3-219: host C stub vs rust/rtw_debug_proc_ps_info.o (proc ps_info / wmmps / new_bcn_max).
rust-objects-rtw-debug-proc-ps-info:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-ps-info"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_debug_proc_ps_info.o
rust-objects-rtw-debug-proc-ps-info-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_ps_info_c_ref.o \
		tests/host/debug/host_rtw_debug_proc_ps_info_c_ref.c
rust-check-symbols-rtw-debug-proc-ps-info: rust-objects-rtw-debug-proc-ps-info-c rust-objects-rtw-debug-proc-ps-info
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_ps_info_c_ref.o NEW=rust/rtw_debug_proc_ps_info.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_ps_info.allow ALLOW_VACUOUS=1

# W3-164 PR1: host C stub vs rust/rtw_debug_proc_dbg_logs.o (proc rx_logs getter).
rust-objects-rtw-debug-proc-dbg-logs:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-dbg-logs"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) USER_EXTRA_CFLAGS=-DCONFIG_DBG_COUNTER rust/rtw_debug_proc_dbg_logs.o
rust-objects-rtw-debug-proc-dbg-logs-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_dbg_logs_c_ref.o \
		tests/host/debug/host_rtw_debug_proc_dbg_logs_shim.c
rust-check-symbols-rtw-debug-proc-dbg-logs: rust-objects-rtw-debug-proc-dbg-logs-c rust-objects-rtw-debug-proc-dbg-logs
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_dbg_logs_c_ref.o NEW=rust/rtw_debug_proc_dbg_logs.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_dbg_logs.allow ALLOW_VACUOUS=1

# W3-168: host C stub vs rust/rtw_debug_proc_test.o (proc manufacturing test setters).
rust-objects-rtw-debug-proc-test:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-test"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_debug_proc_test.o
rust-objects-rtw-debug-proc-test-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_test_c_ref.o \
		tests/host/debug/host_rtw_debug_proc_test_shim.c
rust-check-symbols-rtw-debug-proc-test: rust-objects-rtw-debug-proc-test-c rust-objects-rtw-debug-proc-test
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_test_c_ref.o NEW=rust/rtw_debug_proc_test.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_test.allow ALLOW_VACUOUS=1

# W3-165: host C stub vs rust/rtw_debug_proc_hw.o (proc hw_info get/set).
rust-objects-rtw-debug-proc-hw:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-hw"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_debug_proc_hw.o
rust-objects-rtw-debug-proc-hw-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_hw_c_ref.o \
		tests/host/debug/host_rtw_debug_proc_hw_shim.c
rust-check-symbols-rtw-debug-proc-hw: rust-objects-rtw-debug-proc-hw-c rust-objects-rtw-debug-proc-hw
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_hw_c_ref.o NEW=rust/rtw_debug_proc_hw.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_hw.allow ALLOW_VACUOUS=1

# W3-166: host C stub vs rust/rtw_debug_proc_signal.o (proc rx_signal get/set).
rust-objects-rtw-debug-proc-signal:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-signal"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_debug_proc_signal.o
rust-objects-rtw-debug-proc-signal-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_signal_c_ref.o \
		tests/host/debug/host_rtw_debug_proc_signal_shim.c
rust-check-symbols-rtw-debug-proc-signal: rust-objects-rtw-debug-proc-signal-c rust-objects-rtw-debug-proc-signal
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_signal_c_ref.o NEW=rust/rtw_debug_proc_signal.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_signal.allow ALLOW_VACUOUS=1

# W3-203: host C oracle vs rust/rtw_debug_proc_ht.o (proc HT registry get/set).
rust-objects-rtw-debug-proc-ht:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-ht"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_debug_proc_ht.o
rust-objects-rtw-debug-proc-ht-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_ht_c_ref.o \
		tests/host/debug/debug_proc_ht_c_oracle.c
rust-check-symbols-rtw-debug-proc-ht: rust-objects-rtw-debug-proc-ht-c rust-objects-rtw-debug-proc-ht
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_ht_c_ref.o NEW=rust/rtw_debug_proc_ht.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_ht.allow ALLOW_VACUOUS=1

# W3-217/W3-218: host C oracle vs rust/rtw_debug_proc_wow.o (WoWLAN registry + GPIO + pattern get/set).
rust-objects-rtw-debug-proc-wow:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-wow"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) CONFIG_WOWLAN=y CONFIG_GPIO_WAKEUP=y -C $(KSRC) M=$(shell pwd) rust/rtw_debug_proc_wow.o
rust-objects-rtw-debug-proc-wow-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-DCONFIG_WOWLAN -DCONFIG_GPIO_WAKEUP \
		-o tests/host/debug/debug_proc_wow_c_ref.o \
		tests/host/debug/debug_proc_wow_c_oracle.c
rust-check-symbols-rtw-debug-proc-wow: rust-objects-rtw-debug-proc-wow-c rust-objects-rtw-debug-proc-wow
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_wow_c_ref.o NEW=rust/rtw_debug_proc_wow.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_wow.allow ALLOW_VACUOUS=1

# W3-235: host C oracle vs rust/rtw_debug_proc_wow_keepalive.o (keep-alive pattern dump).
rust-objects-rtw-debug-proc-wow-keepalive:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-wow-keepalive"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) CONFIG_WOWLAN=y CONFIG_WOW_KEEP_ALIVE_PATTERN=y -C $(KSRC) M=$(shell pwd) rust/rtw_debug_proc_wow_keepalive.o
rust-objects-rtw-debug-proc-wow-keepalive-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-DCONFIG_WOWLAN -DCONFIG_WOW_KEEP_ALIVE_PATTERN \
		-o tests/host/debug/debug_proc_wow_keepalive_c_ref.o \
		tests/host/debug/debug_proc_wow_keepalive_c_oracle.c
rust-check-symbols-rtw-debug-proc-wow-keepalive: rust-objects-rtw-debug-proc-wow-keepalive-c rust-objects-rtw-debug-proc-wow-keepalive
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_wow_keepalive_c_ref.o NEW=rust/rtw_debug_proc_wow_keepalive.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_wow_keepalive.allow ALLOW_VACUOUS=1

# W3-236: host C oracle vs rust/rtw_debug_proc_wow_p2p.o (P2P WoWLAN trigger info proc).
rust-objects-rtw-debug-proc-wow-p2p:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-wow-p2p"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) CONFIG_P2P_WOWLAN=y -C $(KSRC) M=$(shell pwd) rust/rtw_debug_proc_wow_p2p.o
rust-objects-rtw-debug-proc-wow-p2p-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-DCONFIG_P2P_WOWLAN \
		-o tests/host/debug/debug_proc_wow_p2p_c_ref.o \
		tests/host/debug/debug_proc_wow_p2p_c_oracle.c
rust-check-symbols-rtw-debug-proc-wow-p2p: rust-objects-rtw-debug-proc-wow-p2p-c rust-objects-rtw-debug-proc-wow-p2p
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_wow_p2p_c_ref.o NEW=rust/rtw_debug_proc_wow_p2p.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_wow_p2p.allow ALLOW_VACUOUS=1

# W3-207: host C oracle vs rust/rtw_debug_proc_amsdu.o (proc tx AMSDU get/set).
rust-objects-rtw-debug-proc-amsdu:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-amsdu"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_debug_proc_amsdu.o
rust-objects-rtw-debug-proc-amsdu-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_tx_amsdu_c_ref.o \
		tests/host/debug/debug_proc_tx_amsdu_c_oracle.c
rust-check-symbols-rtw-debug-proc-amsdu: rust-objects-rtw-debug-proc-amsdu-c rust-objects-rtw-debug-proc-amsdu
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_tx_amsdu_c_ref.o NEW=rust/rtw_debug_proc_amsdu.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_amsdu.allow ALLOW_VACUOUS=1

# W3-211: host C oracle vs rust/rtw_debug_proc_phy_cap.o (proc PHY cap registry get/set).
rust-objects-rtw-debug-proc-phy-cap:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-phy-cap"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_debug_proc_phy_cap.o
rust-objects-rtw-debug-proc-phy-cap-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_phy_cap_registry_c_ref.o \
		tests/host/debug/debug_proc_phy_cap_registry_c_oracle.c
rust-check-symbols-rtw-debug-proc-phy-cap: rust-objects-rtw-debug-proc-phy-cap-c rust-objects-rtw-debug-proc-phy-cap
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_phy_cap_registry_c_ref.o NEW=rust/rtw_debug_proc_phy_cap.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_phy_cap.allow ALLOW_VACUOUS=1

# W3-222: host C oracle vs rust/rtw_debug_proc_mcc.o (MCC registry proc setters).
# The flag set must be drv_conf.h-valid (MCC_MODE requires CONCURRENT_MODE and
# forbids BT_COEXIST/TDLS) or the T21 cfg generation aborts; CONFIG_MCC_MODE=y
# feeds -DCONFIG_MCC_MODE to the cfgs generation so the unit compiles with
# --cfg=config_mcc_mode like the C oracle's -DCONFIG_MCC_MODE.
rust-objects-rtw-debug-proc-mcc:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-mcc"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) CONFIG_MCC_MODE=y CONFIG_CONCURRENT_MODE=y CONFIG_BT_COEXIST=n \
		USER_EXTRA_CFLAGS="-DCONFIG_CONCURRENT_MODE -DCONFIG_MCC_PHYDM_OFFLOAD" \
		RUSTFLAGS="--cfg config_mcc_phydm_offload" -C $(KSRC) M=$(shell pwd) rust/rtw_debug_proc_mcc.o
rust-objects-rtw-debug-proc-mcc-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -Wno-unused-function -O2 \
		-I$(shell pwd)/tests/host/include \
		-DCONFIG_MCC_MODE -DCONFIG_MCC_PHYDM_OFFLOAD -DHOST_MCC_L1_REF \
		-o tests/host/debug/debug_proc_mcc_c_ref.o \
		tests/host/debug/debug_proc_mcc_l1_ref.c
rust-check-symbols-rtw-debug-proc-mcc: rust-objects-rtw-debug-proc-mcc-c rust-objects-rtw-debug-proc-mcc
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_mcc_c_ref.o NEW=rust/rtw_debug_proc_mcc.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_mcc.allow ALLOW_VACUOUS=1

# W3-225: host C stub vs rust/rtw_debug_proc_lps_tp.o (LPS-chk-by-TP debug procs).
rust-objects-rtw-debug-proc-lps-tp:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-lps-tp"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) USER_EXTRA_CFLAGS=-DCONFIG_LPS_CHK_BY_TP \
		RUSTFLAGS="--cfg config_lps_chk_by_tp" -C $(KSRC) M=$(shell pwd) \
		rust/rtw_debug_proc_lps_tp.o
rust-objects-rtw-debug-proc-lps-tp-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_lps_tp_c_ref.o \
		tests/host/debug/host_rtw_debug_proc_lps_tp_c_ref.c
rust-check-symbols-rtw-debug-proc-lps-tp: rust-objects-rtw-debug-proc-lps-tp-c rust-objects-rtw-debug-proc-lps-tp
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_lps_tp_c_ref.o NEW=rust/rtw_debug_proc_lps_tp.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_lps_tp.allow ALLOW_VACUOUS=1

# W3-227: host C stub vs rust/rtw_debug_proc_ack.o (ACK timeout debug procs).
rust-objects-rtw-debug-proc-ack:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-ack"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_debug_proc_ack.o
rust-objects-rtw-debug-proc-ack-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_ack_c_ref.o \
		tests/host/debug/host_rtw_debug_proc_ack_c_ref.c
rust-check-symbols-rtw-debug-proc-ack: rust-objects-rtw-debug-proc-ack-c rust-objects-rtw-debug-proc-ack
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_ack_c_ref.o NEW=rust/rtw_debug_proc_ack.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_ack.allow ALLOW_VACUOUS=1

# W3-230: host C stub vs rust/rtw_debug_proc_cal.o (proc IQK/LCK cal test get/set).
rust-objects-rtw-debug-proc-cal:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-cal"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) USER_EXTRA_CFLAGS=-DCONFIG_DBG_RF_CAL \
		RUSTFLAGS="--cfg config_dbg_rf_cal" -C $(KSRC) M=$(shell pwd) \
		rust/rtw_debug_proc_cal.o
rust-objects-rtw-debug-proc-cal-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_cal_c_ref.o \
		tests/host/debug/host_rtw_debug_proc_cal_c_ref.c
rust-check-symbols-rtw-debug-proc-cal: rust-objects-rtw-debug-proc-cal-c rust-objects-rtw-debug-proc-cal
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_cal_c_ref.o NEW=rust/rtw_debug_proc_cal.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_cal.allow ALLOW_VACUOUS=1

# W3-231: host C stub vs rust/rtw_debug_proc_pci.o (PCI conf space proc setters).
rust-objects-rtw-debug-proc-pci:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 CONFIG_PCI_HCI=y rust-objects-rtw-debug-proc-pci"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) CONFIG_PCI_HCI=y -C $(KSRC) M=$(shell pwd) \
		rust/rtw_debug_proc_pci.o
rust-objects-rtw-debug-proc-pci-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_pci_c_ref.o \
		tests/host/debug/host_rtw_debug_proc_pci_c_ref.c
rust-check-symbols-rtw-debug-proc-pci: rust-objects-rtw-debug-proc-pci-c rust-objects-rtw-debug-proc-pci
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_pci_c_ref.o NEW=rust/rtw_debug_proc_pci.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_pci.allow ALLOW_VACUOUS=1

# W3-233: host C stub vs rust/rtw_debug_proc_rings.o (TRX ring proc dumps).
rust-objects-rtw-debug-proc-rings:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 CONFIG_PCI_HCI=y rust-objects-rtw-debug-proc-rings"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) CONFIG_PCI_HCI=y USER_EXTRA_CFLAGS=-DDBG_TXBD_DESC_DUMP -C $(KSRC) M=$(shell pwd) \
		rust/rtw_debug_proc_rings.o
rust-objects-rtw-debug-proc-rings-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_rings_c_ref.o \
		tests/host/debug/host_rtw_debug_proc_rings_c_ref.c
rust-check-symbols-rtw-debug-proc-rings: rust-objects-rtw-debug-proc-rings-c rust-objects-rtw-debug-proc-rings
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_rings_c_ref.o NEW=rust/rtw_debug_proc_rings.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_rings.allow ALLOW_VACUOUS=1

# W3-234: host C stub vs rust/rtw_debug_proc_rtkm.o (RTKM prealloc buffer info proc).
rust-objects-rtw-debug-proc-rtkm:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-rtkm"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) USER_EXTRA_CFLAGS=-DCONFIG_PREALLOC_RX_SKB_BUFFER -C $(KSRC) M=$(shell pwd) \
		rust/rtw_debug_proc_rtkm.o
rust-objects-rtw-debug-proc-rtkm-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_rtkm_c_ref.o \
		tests/host/debug/host_rtw_debug_proc_rtkm_c_ref.c
rust-check-symbols-rtw-debug-proc-rtkm: rust-objects-rtw-debug-proc-rtkm-c rust-objects-rtw-debug-proc-rtkm
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_rtkm_c_ref.o NEW=rust/rtw_debug_proc_rtkm.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_rtkm.allow ALLOW_VACUOUS=1

# W3-214: host C oracle vs rust/rtw_debug_proc_misc.o (malloc cnt + best channel procs).
rust-objects-rtw-debug-proc-misc:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-misc"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) USER_EXTRA_CFLAGS=-DDBG_MEMORY_LEAK rust/rtw_debug_proc_misc.o
rust-objects-rtw-debug-proc-misc-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-DDBG_MEMORY_LEAK -DCONFIG_FIND_BEST_CHANNEL \
		-o tests/host/debug/debug_proc_misc_c_ref.o \
		tests/host/debug/debug_proc_misc_c_oracle.c
rust-check-symbols-rtw-debug-proc-misc: rust-objects-rtw-debug-proc-misc-c rust-objects-rtw-debug-proc-misc
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_misc_c_ref.o NEW=rust/rtw_debug_proc_misc.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_misc.allow ALLOW_VACUOUS=1

# W3-220: host C oracle vs rust/rtw_debug_proc_monitor.o (monitor + simple_config + xmit_block).
rust-objects-rtw-debug-proc-monitor:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-monitor"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) USER_EXTRA_CFLAGS="-DRTW_SIMPLE_CONFIG -DDBG_XMIT_BLOCK" -C $(KSRC) M=$(shell pwd) rust/rtw_debug_proc_monitor.o
rust-objects-rtw-debug-proc-monitor-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-DRTW_SIMPLE_CONFIG -DDBG_XMIT_BLOCK \
		-o tests/host/debug/debug_proc_monitor_c_ref.o \
		tests/host/debug/debug_proc_monitor_c_oracle.c
rust-check-symbols-rtw-debug-proc-monitor: rust-objects-rtw-debug-proc-monitor-c rust-objects-rtw-debug-proc-monitor
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_monitor_c_ref.o NEW=rust/rtw_debug_proc_monitor.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_monitor.allow ALLOW_VACUOUS=1

# W3-221: host C oracle vs rust/rtw_debug_proc_tx_mgmt.o (11w TX mgmt inject test procs).
rust-objects-rtw-debug-proc-tx-mgmt:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-tx-mgmt"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_debug_proc_tx_mgmt.o
rust-objects-rtw-debug-proc-tx-mgmt-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_tx_mgmt_c_ref.o \
		tests/host/debug/debug_proc_tx_mgmt_c_oracle.c
rust-check-symbols-rtw-debug-proc-tx-mgmt: rust-objects-rtw-debug-proc-tx-mgmt-c rust-objects-rtw-debug-proc-tx-mgmt
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_tx_mgmt_c_ref.o NEW=rust/rtw_debug_proc_tx_mgmt.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_tx_mgmt.allow ALLOW_VACUOUS=1

# W3-224: host C stub vs rust/rtw_debug_proc_txss.o (TXSS-by-TP debug procs).
rust-objects-rtw-debug-proc-txss:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-txss"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) \
		USER_EXTRA_CFLAGS='-DCONFIG_CTRL_TXSS_BY_TP -DDBG_CTRL_TXSS' \
		RUSTFLAGS="--cfg config_ctrl_txss_by_tp --cfg config_dbg_ctrl_txss" \
		rust/rtw_debug_proc_txss.o
rust-objects-rtw-debug-proc-txss-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_txss_c_ref.o \
		tests/host/debug/host_rtw_debug_proc_txss_c_ref.c
rust-check-symbols-rtw-debug-proc-txss: rust-objects-rtw-debug-proc-txss-c rust-objects-rtw-debug-proc-txss
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_txss_c_ref.o NEW=rust/rtw_debug_proc_txss.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_txss.allow ALLOW_VACUOUS=1

# W3-215: host C oracle vs rust/rtw_debug_proc_btcoex.o (proc btcoex dbg get/set + info).
rust-objects-rtw-debug-proc-btcoex:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-btcoex"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_debug_proc_btcoex.o
rust-objects-rtw-debug-proc-btcoex-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include -DCONFIG_BT_COEXIST \
		-o tests/host/debug/debug_proc_btcoex_c_ref.o \
		tests/host/debug/debug_proc_btcoex_l1_ref.c
rust-check-symbols-rtw-debug-proc-btcoex: rust-objects-rtw-debug-proc-btcoex-c rust-objects-rtw-debug-proc-btcoex
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_btcoex_c_ref.o NEW=rust/rtw_debug_proc_btcoex.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_btcoex.allow ALLOW_VACUOUS=1

# W3-208: host C oracle vs rust/rtw_debug_proc_vht.o (proc vht_24g_enable get/set).
rust-objects-rtw-debug-proc-vht:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-vht"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_debug_proc_vht.o
rust-objects-rtw-debug-proc-vht-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_vht_c_ref.o \
		tests/host/debug/debug_proc_vht_c_oracle.c
rust-check-symbols-rtw-debug-proc-vht: rust-objects-rtw-debug-proc-vht-c rust-objects-rtw-debug-proc-vht
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_vht_c_ref.o NEW=rust/rtw_debug_proc_vht.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_vht.allow ALLOW_VACUOUS=1

# W3-212: host C oracle vs rust/rtw_debug_proc_tdls.o (proc TDLS enable get/set + function info).
rust-objects-rtw-debug-proc-tdls:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-tdls"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) CONFIG_TDLS=y -C $(KSRC) M=$(shell pwd) rust/rtw_debug_proc_tdls.o
rust-objects-rtw-debug-proc-tdls-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_tdls_c_ref.o \
		tests/host/debug/debug_proc_tdls_c_oracle.c
rust-check-symbols-rtw-debug-proc-tdls: rust-objects-rtw-debug-proc-tdls-c rust-objects-rtw-debug-proc-tdls
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_tdls_c_ref.o NEW=rust/rtw_debug_proc_tdls.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_tdls.allow ALLOW_VACUOUS=1

# W3-209: host C oracle vs rust/rtw_debug_proc_fwps.o (proc en_fwps get/set).
rust-objects-rtw-debug-proc-fwps:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-fwps"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_debug_proc_fwps.o
rust-objects-rtw-debug-proc-fwps-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_fwps_c_ref.o \
		tests/host/debug/debug_proc_fwps_c_oracle.c
rust-check-symbols-rtw-debug-proc-fwps: rust-objects-rtw-debug-proc-fwps-c rust-objects-rtw-debug-proc-fwps
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_fwps_c_ref.o NEW=rust/rtw_debug_proc_fwps.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_fwps.allow ALLOW_VACUOUS=1

# W3-228/W3-229: host C oracle vs rust/rtw_debug_proc_fw_offload.o (fw_offload + fw_tbtt_rpt).
rust-objects-rtw-debug-proc-fw-offload:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-fw-offload"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) \
		USER_EXTRA_CFLAGS=-DCONFIG_FW_HANDLE_TXBCN \
		rust/rtw_debug_proc_fw_offload.o
rust-objects-rtw-debug-proc-fw-offload-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-DCONFIG_FW_HANDLE_TXBCN \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_fw_offload_c_ref.o \
		tests/host/debug/debug_proc_fw_offload_c_oracle.c
rust-check-symbols-rtw-debug-proc-fw-offload: rust-objects-rtw-debug-proc-fw-offload-c rust-objects-rtw-debug-proc-fw-offload
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_fw_offload_c_ref.o NEW=rust/rtw_debug_proc_fw_offload.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_fw_offload.allow ALLOW_VACUOUS=1

# W3-226: host C oracle vs rust/rtw_debug_proc_smps.o (proc static SMPS get/set).
rust-objects-rtw-debug-proc-smps:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-smps"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) \
		USER_EXTRA_CFLAGS=-DCONFIG_SUPPORT_STATIC_SMPS \
		rust/rtw_debug_proc_smps.o
rust-objects-rtw-debug-proc-smps-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-DCONFIG_SUPPORT_STATIC_SMPS \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_smps_c_ref.o \
		tests/host/debug/debug_proc_smps_c_oracle.c
rust-check-symbols-rtw-debug-proc-smps: rust-objects-rtw-debug-proc-smps-c rust-objects-rtw-debug-proc-smps
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_smps_c_ref.o NEW=rust/rtw_debug_proc_smps.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_smps.allow ALLOW_VACUOUS=1

# W3-216: host C oracle vs rust/rtw_debug_proc_sreset.o (rf4ce_state + sreset procs).
rust-objects-rtw-debug-proc-sreset:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-sreset"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) \
		USER_EXTRA_CFLAGS='-DDBG_CONFIG_ERROR_DETECT -DCONFIG_RF4CE_COEXIST' \
		rust/rtw_debug_proc_sreset.o
rust-objects-rtw-debug-proc-sreset-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-DCONFIG_BT_COEXIST -DCONFIG_RF4CE_COEXIST -DDBG_CONFIG_ERROR_DETECT \
		-o tests/host/debug/debug_proc_sreset_c_ref.o \
		tests/host/debug/debug_proc_sreset_c_oracle.c
rust-check-symbols-rtw-debug-proc-sreset: rust-objects-rtw-debug-proc-sreset-c rust-objects-rtw-debug-proc-sreset
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_sreset_c_ref.o NEW=rust/rtw_debug_proc_sreset.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_sreset.allow ALLOW_VACUOUS=1

# W3-210: host C oracle vs rust/rtw_debug_phy_cap.o (PHY cap dump helpers).
rust-objects-rtw-debug-phy-cap:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-phy-cap"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_debug_phy_cap.o
rust-objects-rtw-debug-phy-cap-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-DCONFIG_80211AC_VHT -DCONFIG_BEAMFORMING -DPHY_CAP_C_REF \
		-o tests/host/debug/debug_phy_cap_c_ref.o \
		tests/host/debug/debug_phy_cap_c_oracle.c
rust-check-symbols-rtw-debug-phy-cap: rust-objects-rtw-debug-phy-cap-c rust-objects-rtw-debug-phy-cap
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_phy_cap_c_ref.o NEW=rust/rtw_debug_phy_cap.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_phy_cap.allow ALLOW_VACUOUS=1

# W3-204: host C stub vs rust/rtw_debug_proc_ampdu.o (proc rx_ampdu get/set).
rust-objects-rtw-debug-proc-ampdu:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-debug-proc-ampdu"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_debug_proc_ampdu.o
rust-objects-rtw-debug-proc-ampdu-c:
	@mkdir -p tests/host/debug
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/debug/debug_proc_ampdu_c_ref.o \
		tests/host/debug/host_rtw_debug_proc_ampdu_l1_shim.c
rust-check-symbols-rtw-debug-proc-ampdu: rust-objects-rtw-debug-proc-ampdu-c rust-objects-rtw-debug-proc-ampdu
	$(MAKE) rust-check-symbols OLD=tests/host/debug/debug_proc_ampdu_c_ref.o NEW=rust/rtw_debug_proc_ampdu.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_debug_proc_ampdu.allow ALLOW_VACUOUS=1

# W3-94 follow-up PR4: host C oracle (ps deny shim) vs rust/rtw_pwrctrl.o.
rust-objects-rtw-pwrctrl:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-pwrctrl"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_pwrctrl.o
rust-objects-rtw-pwrctrl-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I tests/host/include -I include \
		-include tests/host/include/host_autoconf.h \
		-o tests/host/pwrctrl/ps_deny_c_ref.o \
		tests/host/pwrctrl/host_pwrctrl_ps_deny_shim.c
rust-check-symbols-rtw-pwrctrl: rust-objects-rtw-pwrctrl-c rust-objects-rtw-pwrctrl
	$(MAKE) rust-check-symbols OLD=tests/host/pwrctrl/ps_deny_c_ref.o NEW=rust/rtw_pwrctrl.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_pwrctrl.allow ALLOW_VACUOUS=1

# W3-167: host C oracle vs rust/rtw_pwrctrl_ips.o (IPS enter/leave).
rust-objects-rtw-pwrctrl-ips:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-pwrctrl-ips"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_pwrctrl_ips.o
rust-objects-rtw-pwrctrl-ips-c:
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I tests/host/include \
		-o tests/host/pwrctrl/ips_c_ref.o \
		tests/host/pwrctrl/host_pwrctrl_ips_shim.c
rust-check-symbols-rtw-pwrctrl-ips: rust-objects-rtw-pwrctrl-ips-c rust-objects-rtw-pwrctrl-ips
	$(MAKE) rust-check-symbols OLD=tests/host/pwrctrl/ips_c_ref.o NEW=rust/rtw_pwrctrl_ips.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_pwrctrl_ips.allow ALLOW_VACUOUS=1

# W3-172: host C oracle vs rust/rtw_pwrctrl_fw_ps.o (DBG FW PS state poll).
rust-objects-rtw-pwrctrl-fw-ps:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-pwrctrl-fw-ps"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_pwrctrl_fw_ps.o
rust-objects-rtw-pwrctrl-fw-ps-c:
	@mkdir -p tests/host/pwrctrl
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/pwrctrl/fw_ps_c_ref.o \
		tests/host/pwrctrl/host_pwrctrl_fw_ps_shim.c
rust-check-symbols-rtw-pwrctrl-fw-ps: rust-objects-rtw-pwrctrl-fw-ps-c rust-objects-rtw-pwrctrl-fw-ps
	$(MAKE) rust-check-symbols OLD=tests/host/pwrctrl/fw_ps_c_ref.o NEW=rust/rtw_pwrctrl_fw_ps.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_pwrctrl_fw_ps.allow ALLOW_VACUOUS=1

# W3-173: host C oracle vs rust/rtw_pwrctrl_ps.o (IPS ps_processor loop).
rust-objects-rtw-pwrctrl-ps:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-pwrctrl-ps"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_pwrctrl_ps.o
rust-objects-rtw-pwrctrl-ps-c:
	@mkdir -p tests/host/pwrctrl
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/pwrctrl/ps_processor_c_ref.o \
		tests/host/pwrctrl/host_pwrctrl_ps_processor_shim.c
rust-check-symbols-rtw-pwrctrl-ps: rust-objects-rtw-pwrctrl-ps-c rust-objects-rtw-pwrctrl-ps
	$(MAKE) rust-check-symbols OLD=tests/host/pwrctrl/ps_processor_c_ref.o NEW=rust/rtw_pwrctrl_ps.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_pwrctrl_ps.allow ALLOW_VACUOUS=1

# W3-174: host C oracle vs rust/rtw_pwrctrl_lps_tp.o (LPS leave-by-TP check).
rust-objects-rtw-pwrctrl-lps-tp:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-pwrctrl-lps-tp"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_pwrctrl_lps_tp.o
rust-objects-rtw-pwrctrl-lps-tp-c:
	@mkdir -p tests/host/pwrctrl
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-DHOST_PWRCTRL_LPS_TP_TEST \
		-o tests/host/pwrctrl/lps_tp_c_ref.o \
		tests/host/pwrctrl/host_pwrctrl_lps_tp_shim.c
rust-check-symbols-rtw-pwrctrl-lps-tp: rust-objects-rtw-pwrctrl-lps-tp-c rust-objects-rtw-pwrctrl-lps-tp
	$(MAKE) rust-check-symbols OLD=tests/host/pwrctrl/lps_tp_c_ref.o NEW=rust/rtw_pwrctrl_lps_tp.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_pwrctrl_lps_tp.allow ALLOW_VACUOUS=1

# W3-181: host C oracle vs rust/rtw_pwrctrl_lps_exec.o (LPS exec + RFON ctrl).
rust-objects-rtw-pwrctrl-lps-exec:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-pwrctrl-lps-exec"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_pwrctrl_lps_exec.o
rust-objects-rtw-pwrctrl-lps-exec-c:
	@mkdir -p tests/host/pwrctrl
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/pwrctrl/lps_exec_c_ref.o \
		tests/host/pwrctrl/host_pwrctrl_lps_exec_shim.c
rust-check-symbols-rtw-pwrctrl-lps-exec: rust-objects-rtw-pwrctrl-lps-exec-c rust-objects-rtw-pwrctrl-lps-exec
	$(MAKE) rust-check-symbols OLD=tests/host/pwrctrl/lps_exec_c_ref.o NEW=rust/rtw_pwrctrl_lps_exec.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_pwrctrl_lps_exec.allow ALLOW_VACUOUS=1

# W3-175: host C oracle vs rust/rtw_pwrctrl_rpwm.o (CPWM polling).
rust-objects-rtw-pwrctrl-rpwm:
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_pwrctrl_rpwm.o
rust-objects-rtw-pwrctrl-rpwm-c:
	gcc -c -Wall -Wextra -Werror -O2 -DHOST_PWRCTRL_RPWM_TEST \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/pwrctrl/rpwm_c_ref.o \
		tests/host/pwrctrl/host_pwrctrl_rpwm_shim.c
rust-check-symbols-rtw-pwrctrl-rpwm: rust-objects-rtw-pwrctrl-rpwm-c rust-objects-rtw-pwrctrl-rpwm
	$(MAKE) rust-check-symbols OLD=tests/host/pwrctrl/rpwm_c_ref.o NEW=rust/rtw_pwrctrl_rpwm.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_pwrctrl_rpwm.allow ALLOW_VACUOUS=1

# W3-188: host C oracle vs rust/rtw_pwrctrl_cpwm_int.o (CPWM int + leave check).
rust-objects-rtw-pwrctrl-cpwm-int:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-pwrctrl-cpwm-int"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_pwrctrl_cpwm_int.o
rust-objects-rtw-pwrctrl-cpwm-int-c:
	@mkdir -p tests/host/pwrctrl
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 -DHOST_PWRCTRL_CPWM_INT_TEST \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/pwrctrl/cpwm_int_c_ref.o \
		tests/host/pwrctrl/host_pwrctrl_cpwm_int_shim.c
rust-check-symbols-rtw-pwrctrl-cpwm-int: rust-objects-rtw-pwrctrl-cpwm-int-c rust-objects-rtw-pwrctrl-cpwm-int
	$(MAKE) rust-check-symbols OLD=tests/host/pwrctrl/cpwm_int_c_ref.o NEW=rust/rtw_pwrctrl_cpwm_int.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_pwrctrl_cpwm_int.allow ALLOW_VACUOUS=1

# W3-179: host C oracle vs rust/rtw_pwrctrl_alive.o (register task/IO alive).
rust-objects-rtw-pwrctrl-alive:
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_pwrctrl_alive.o
rust-objects-rtw-pwrctrl-alive-c:
	@mkdir -p tests/host/pwrctrl
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-DCONFIG_DETECT_CPWM_BY_POLLING \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/pwrctrl/alive_c_ref.o \
		tests/host/pwrctrl/host_pwrctrl_alive_shim.c
rust-check-symbols-rtw-pwrctrl-alive: rust-objects-rtw-pwrctrl-alive-c rust-objects-rtw-pwrctrl-alive
	$(MAKE) rust-check-symbols OLD=tests/host/pwrctrl/alive_c_ref.o NEW=rust/rtw_pwrctrl_alive.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_pwrctrl_alive.allow ALLOW_VACUOUS=1

# W3-182: host C oracle vs rust/rtw_pwrctrl_wow.o (WoWLAN LPS level swap).
rust-objects-rtw-pwrctrl-wow:
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) CONFIG_WOWLAN=y rust/rtw_pwrctrl_wow.o
rust-objects-rtw-pwrctrl-wow-c:
	@mkdir -p tests/host/pwrctrl
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/pwrctrl/wow_lps_c_ref.o \
		tests/host/pwrctrl/host_pwrctrl_wow_lps_shim.c
rust-check-symbols-rtw-pwrctrl-wow: rust-objects-rtw-pwrctrl-wow-c rust-objects-rtw-pwrctrl-wow
	$(MAKE) rust-check-symbols OLD=tests/host/pwrctrl/wow_lps_c_ref.o NEW=rust/rtw_pwrctrl_wow.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_pwrctrl_wow.allow ALLOW_VACUOUS=1

# W3-183: host C oracle vs rust/rtw_pwrctrl_ps_rdy.o (PS ready gate).
rust-objects-rtw-pwrctrl-ps-rdy:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-pwrctrl-ps-rdy"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_pwrctrl_ps_rdy.o
rust-objects-rtw-pwrctrl-ps-rdy-c:
	@mkdir -p tests/host/pwrctrl
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 -DCONFIG_WOWLAN \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/pwrctrl/ps_rdy_c_ref.o \
		tests/host/pwrctrl/host_pwrctrl_ps_rdy_shim.c
rust-check-symbols-rtw-pwrctrl-ps-rdy: rust-objects-rtw-pwrctrl-ps-rdy-c rust-objects-rtw-pwrctrl-ps-rdy
	$(MAKE) rust-check-symbols OLD=tests/host/pwrctrl/ps_rdy_c_ref.o NEW=rust/rtw_pwrctrl_ps_rdy.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_pwrctrl_ps_rdy.allow ALLOW_VACUOUS=1

# W3-184: host C oracle vs rust/rtw_pwrctrl_pm.o (PM ioctl setters).
rust-objects-rtw-pwrctrl-pm:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-pwrctrl-pm"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) CONFIG_WOWLAN=y CONFIG_LPS_1T1R=y rust/rtw_pwrctrl_pm.o
rust-objects-rtw-pwrctrl-pm-c:
	@mkdir -p tests/host/pwrctrl
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-DCONFIG_WOWLAN -DCONFIG_LPS_1T1R \
		-o tests/host/pwrctrl/pm_setters_c_ref.o \
		tests/host/pwrctrl/host_pwrctrl_pm_shim.c
rust-check-symbols-rtw-pwrctrl-pm: rust-objects-rtw-pwrctrl-pm-c rust-objects-rtw-pwrctrl-pm
	$(MAKE) rust-check-symbols OLD=tests/host/pwrctrl/pm_setters_c_ref.o NEW=rust/rtw_pwrctrl_pm.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_pwrctrl_pm.allow ALLOW_VACUOUS=1

# W3-185: host C oracle vs rust/rtw_pwrctrl_fw_ips.o (FW LPS in IPS).
rust-objects-rtw-pwrctrl-fw-ips:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-pwrctrl-fw-ips"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) CONFIG_FWLPS_IN_IPS=y rust/rtw_pwrctrl_fw_ips.o
rust-objects-rtw-pwrctrl-fw-ips-c:
	@mkdir -p tests/host/pwrctrl
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-DCONFIG_FWLPS_IN_IPS -DCONFIG_LPS_LCLK -DCONFIG_BT_COEXIST -DFW_IPS_KERN_REF -Wno-unused-function \
		-o tests/host/pwrctrl/fw_ips_c_ref.o \
		tests/host/pwrctrl/host_pwrctrl_fw_ips_shim.c
rust-check-symbols-rtw-pwrctrl-fw-ips: rust-objects-rtw-pwrctrl-fw-ips-c rust-objects-rtw-pwrctrl-fw-ips
	$(MAKE) rust-check-symbols OLD=tests/host/pwrctrl/fw_ips_c_ref.o NEW=rust/rtw_pwrctrl_fw_ips.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_pwrctrl_fw_ips.allow ALLOW_VACUOUS=1

# W3-187: host C oracle vs rust/rtw_pwrctrl_set_ps.o (rtw_set_ps_mode).
rust-objects-rtw-pwrctrl-set-ps:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-pwrctrl-set-ps"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_pwrctrl_set_ps.o
rust-objects-rtw-pwrctrl-set-ps-c:
	@mkdir -p tests/host/pwrctrl
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-DCONFIG_BT_COEXIST -DCONFIG_FW_MULTI_PORT_SUPPORT -DCONFIG_LPS -DCONFIG_LPS_LCLK \
		-DCONFIG_LPS_PG -DCONFIG_WOWLAN \
		-o tests/host/pwrctrl/set_ps_c_ref.o \
		tests/host/pwrctrl/host_pwrctrl_set_ps_shim.c
rust-check-symbols-rtw-pwrctrl-set-ps: rust-objects-rtw-pwrctrl-set-ps-c rust-objects-rtw-pwrctrl-set-ps
	$(MAKE) rust-check-symbols OLD=tests/host/pwrctrl/set_ps_c_ref.o NEW=rust/rtw_pwrctrl_set_ps.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_pwrctrl_set_ps.allow ALLOW_VACUOUS=1


# W3-191: host C oracle vs rust/rtw_beamforming_cmd.o (cmd/traffic leaf).
rust-objects-rtw-beamforming-cmd:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-beamforming-cmd"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_beamforming_cmd.o
rust-objects-rtw-beamforming-cmd-c:
	@mkdir -p tests/host/beamforming
	gcc -c -Wall -Wextra -Werror -O2 -I$(shell pwd)/tests/host/include \
		-o tests/host/beamforming/bf_cmd_traffic_kern_c_ref.o \
		tests/host/beamforming/bf_cmd_traffic_kern_c_ref.c
rust-check-symbols-rtw-beamforming-cmd: rust-objects-rtw-beamforming-cmd-c rust-objects-rtw-beamforming-cmd
	$(MAKE) rust-check-symbols OLD=tests/host/beamforming/bf_cmd_traffic_kern_c_ref.o NEW=rust/rtw_beamforming_cmd.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_beamforming_cmd.allow ALLOW_VACUOUS=1

# W3-189: host C oracle vs rust/rtw_pwrctrl_init.o (pwrctrl priv init part 1).
rust-objects-rtw-pwrctrl-init:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-pwrctrl-init"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_pwrctrl_init.o
rust-objects-rtw-pwrctrl-init-c:
	@mkdir -p tests/host/pwrctrl
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-DCONFIG_CONCURRENT_MODE -DCONFIG_LPS_LCLK -DCONFIG_LPS_PG -DCONFIG_RESUME_IN_WORKQUEUE \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/pwrctrl/init_part1_c_ref.o \
		tests/host/pwrctrl/host_pwrctrl_init_shim.c
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-DCONFIG_CONCURRENT_MODE -DCONFIG_LPS_LCLK -DCONFIG_LPS_PG -DCONFIG_RESUME_IN_WORKQUEUE \
		-DCONFIG_WOWLAN -DCONFIG_LPS_ACK -DCONFIG_LPS_POFF \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/pwrctrl/init_part2_c_ref.o \
		tests/host/pwrctrl/host_pwrctrl_init_p2_shim.c
	ld -r -o tests/host/pwrctrl/init_c_ref.o \
		tests/host/pwrctrl/init_part1_c_ref.o tests/host/pwrctrl/init_part2_c_ref.o
rust-check-symbols-rtw-pwrctrl-init: rust-objects-rtw-pwrctrl-init-c rust-objects-rtw-pwrctrl-init
	$(MAKE) rust-check-symbols OLD=tests/host/pwrctrl/init_c_ref.o NEW=rust/rtw_pwrctrl_init.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_pwrctrl_init.allow ALLOW_VACUOUS=1

# W3-194: host C oracle vs rust/rtw_pwrctrl_resume.o (early suspend + resume WQ).
rust-objects-rtw-pwrctrl-resume:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-pwrctrl-resume"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_pwrctrl_resume.o
	rustc --edition 2021 -C opt-level=2 -C overflow-checks=on \
		--cfg early_suspend --cfg resume_wq \
		--emit=obj=rust/rtw_pwrctrl_resume_l1.o \
		--crate-type rlib rust/rtw_pwrctrl_resume.rs
rust-objects-rtw-pwrctrl-resume-c:
	@mkdir -p tests/host/pwrctrl
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 \
		-I$(shell pwd)/tests/host/include \
		-DCONFIG_HAS_EARLYSUSPEND -DCONFIG_RESUME_IN_WORKQUEUE \
		-o tests/host/pwrctrl/resume_c_ref.o \
		tests/host/pwrctrl/host_pwrctrl_resume_shim.c
rust-check-symbols-rtw-pwrctrl-resume: rust-objects-rtw-pwrctrl-resume-c rust-objects-rtw-pwrctrl-resume
	$(MAKE) rust-check-symbols OLD=tests/host/pwrctrl/resume_c_ref.o NEW=rust/rtw_pwrctrl_resume_l1.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_pwrctrl_resume.allow ALLOW_VACUOUS=1

# W3-195: host C oracle vs rust/rtw_pwrctrl_wakeup.o (pwr wakeup + ips_deny).
rust-objects-rtw-pwrctrl-wakeup:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-pwrctrl-wakeup"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_pwrctrl_wakeup.o
rust-objects-rtw-pwrctrl-wakeup-c:
	@mkdir -p tests/host/pwrctrl
	gcc -c -Wall -Wextra -Werror -Wno-unused-parameter -O2 -DCONFIG_IPS \
		-I$(shell pwd)/tests/host/include \
		-o tests/host/pwrctrl/wakeup_c_ref.o \
		tests/host/pwrctrl/host_pwrctrl_wakeup_shim.c
rust-check-symbols-rtw-pwrctrl-wakeup: rust-objects-rtw-pwrctrl-wakeup-c rust-objects-rtw-pwrctrl-wakeup
	$(MAKE) rust-check-symbols OLD=tests/host/pwrctrl/wakeup_c_ref.o NEW=rust/rtw_pwrctrl_wakeup.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_pwrctrl_wakeup.allow ALLOW_VACUOUS=1

# W3-192: host C oracle vs rust/rtw_beamforming_sound.o (sounding enter hook).
rust-objects-rtw-beamforming-sound:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-beamforming-sound"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_beamforming_sound.o
rust-objects-rtw-beamforming-sound-c:
	@mkdir -p tests/host/beamforming
	gcc -c -Wall -Wextra -Werror -O2 -I$(shell pwd)/tests/host/include \
		-o tests/host/beamforming/bf_sound_enter_kern_c_ref.o \
		tests/host/beamforming/bf_sound_enter_kern_c_ref.c
	gcc -c -Wall -Wextra -Werror -O2 -I$(shell pwd)/tests/host/include \
		-o tests/host/beamforming/bf_sound_leave_kern_c_ref.o \
		tests/host/beamforming/bf_sound_leave_kern_c_ref.c
	ld -r -o tests/host/beamforming/bf_sound_kern_c_ref.o \
		tests/host/beamforming/bf_sound_enter_kern_c_ref.o \
		tests/host/beamforming/bf_sound_leave_kern_c_ref.o
rust-check-symbols-rtw-beamforming-sound: rust-objects-rtw-beamforming-sound-c rust-objects-rtw-beamforming-sound
	$(MAKE) rust-check-symbols OLD=tests/host/beamforming/bf_sound_kern_c_ref.o NEW=rust/rtw_beamforming_sound.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_beamforming_sound.allow ALLOW_VACUOUS=1

# W3-197: legacy update_attrib_txbf_info (v1 beamforming path; 8822B v2 uses rtw_bf_update_attrib).
rust-objects-rtw-beamforming-update-txbf:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-beamforming-update-txbf"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) W3_197_LEGACY_L1=1 -C $(KSRC) M=$(shell pwd) rust/rtw_beamforming.o
rust-objects-rtw-beamforming-update-txbf-c:
	@mkdir -p tests/host/beamforming
	gcc -c -Wall -Wextra -Werror -O2 -I$(shell pwd)/tests/host/include \
		-o tests/host/beamforming/bf_update_txbf_attrib_kern_c_ref.o \
		tests/host/beamforming/bf_update_txbf_attrib_kern_c_ref.c
rust-check-symbols-rtw-beamforming-update-txbf: rust-objects-rtw-beamforming-update-txbf-c rust-objects-rtw-beamforming-update-txbf
	$(MAKE) rust-check-symbols OLD=tests/host/beamforming/bf_update_txbf_attrib_kern_c_ref.o NEW=rust/rtw_beamforming.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_beamforming.allow ALLOW_VACUOUS=1

# W3-201: txvector + STA beamform cap leaf (RTW_BEAMFORMING_VERSION_2).
rust-objects-rtw-beamforming-txvector-cap:
	@test -n "$(KDIR)" || { echo "Usage: make KDIR=… LLVM=1 rust-objects-rtw-beamforming-txvector-cap"; exit 1; }
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) rust/rtw_beamforming.o
rust-objects-rtw-beamforming-txvector-cap-c:
	@mkdir -p tests/host/beamforming
	gcc -c -Wall -Wextra -Werror -O2 -I$(shell pwd)/tests/host/include \
		-o tests/host/beamforming/bf_txvector_cap_kern_c_ref.o \
		tests/host/beamforming/bf_txvector_cap_kern_c_ref.c
rust-check-symbols-rtw-beamforming-txvector-cap: rust-objects-rtw-beamforming-txvector-cap-c rust-objects-rtw-beamforming-txvector-cap
	$(MAKE) rust-check-symbols OLD=tests/host/beamforming/bf_txvector_cap_kern_c_ref.o NEW=rust/rtw_beamforming.o \
		ALLOWLIST=docs/rust-migration/scripts/rtw_beamforming_txvector_cap.allow ALLOW_VACUOUS=1

# Smoke test for check-symbols.sh (T1). Builds only rust/aes_ctr.o via kbuild, not the
# full module. The C reference uses host gcc + HOST_CRYPTO_TEST for speed; production
# L1 on a swap should compare against a kbuild-produced OLD.o from master.
rust-check-symbols-selftest: rust-objects-aes-ctr
	@set -e; \
	drop_fixture=docs/rust-migration/scripts/fixtures/omac1_vs_aes_ctr.allow; \
	rename_fixture=docs/rust-migration/scripts/fixtures/aes_ctr_rename_smoke.allow; \
	tmp_ctr=$$(mktemp /tmp/aes-ctr-ref.XXXXXX.o); \
	tmp_omac=$$(mktemp /tmp/aes-omac1-ref.XXXXXX.o); \
	gcc -c -Wall -I$(shell pwd)/tests/host/include -I$(shell pwd)/core/crypto \
		-DHOST_CRYPTO_TEST -o "$$tmp_ctr" core/crypto/aes-ctr.c; \
	gcc -c -Wall -I$(shell pwd)/tests/host/include -I$(shell pwd)/core/crypto \
		-DHOST_CRYPTO_TEST -o "$$tmp_omac" core/crypto/aes-omac1.c; \
	NM=$(RUST_CHECK_NM) ./docs/rust-migration/scripts/check-symbols.sh "$$tmp_ctr" rust/aes_ctr.o; \
	NM=$(RUST_CHECK_NM) ./docs/rust-migration/scripts/check-symbols.sh "$$tmp_ctr" rust/aes_ctr.o \
		--allowlist "$$rename_fixture"; \
	if NM=$(RUST_CHECK_NM) ./docs/rust-migration/scripts/check-symbols.sh "$$tmp_omac" rust/aes_ctr.o 2>/dev/null; then \
		echo "rust-check-symbols-selftest: expected mismatch without allowlist" >&2; \
		exit 1; \
	fi; \
	NM=$(RUST_CHECK_NM) ./docs/rust-migration/scripts/check-symbols.sh "$$tmp_omac" rust/aes_ctr.o \
		--allowlist "$$drop_fixture" --allow-vacuous; \
	rm -f "$$tmp_ctr" "$$tmp_omac"; \
	echo "rust-check-symbols-selftest: OK"

modules:
	$(MAKE) $(KBUILD_OPTS) -C $(KSRC) M=$(shell pwd) modules

strip:
	$(CROSS_COMPILE)strip $(MODULE_NAME).ko --strip-unneeded

install:
	install -p -m 644 $(MODULE_NAME).ko  $(MODDESTDIR)
	/sbin/depmod -a ${KVER}

uninstall:
	rm -f $(MODDESTDIR)/$(MODULE_NAME).ko
	/sbin/depmod -a ${KVER}

backup_rtlwifi:
	@echo "Making backup rtlwifi drivers"
ifneq (,$(wildcard $(STAGINGMODDIR)/rtl*))
	@tar cPf $(wildcard $(STAGINGMODDIR))/backup_rtlwifi_driver.tar $(wildcard $(STAGINGMODDIR)/rtl*)
	@rm -rf $(wildcard $(STAGINGMODDIR)/rtl*)
endif
ifneq (,$(wildcard $(MODDESTDIR)realtek))
	@tar cPf $(MODDESTDIR)backup_rtlwifi_driver.tar $(MODDESTDIR)realtek
	@rm -fr $(MODDESTDIR)realtek
endif
ifneq (,$(wildcard $(MODDESTDIR)rtl*))
	@tar cPf $(MODDESTDIR)../backup_rtlwifi_driver.tar $(wildcard $(MODDESTDIR)rtl*)
	@rm -fr $(wildcard $(MODDESTDIR)rtl*)
endif
	@/sbin/depmod -a ${KVER}
	@echo "Please reboot your system"

restore_rtlwifi:
	@echo "Restoring backups"
ifneq (,$(wildcard $(STAGINGMODDIR)/backup_rtlwifi_driver.tar))
	@tar xPf $(STAGINGMODDIR)/backup_rtlwifi_driver.tar
	@rm $(STAGINGMODDIR)/backup_rtlwifi_driver.tar
endif
ifneq (,$(wildcard $(MODDESTDIR)backup_rtlwifi_driver.tar))
	@tar xPf $(MODDESTDIR)backup_rtlwifi_driver.tar
	@rm $(MODDESTDIR)backup_rtlwifi_driver.tar
endif
ifneq (,$(wildcard $(MODDESTDIR)../backup_rtlwifi_driver.tar))
	@tar xPf $(MODDESTDIR)../backup_rtlwifi_driver.tar
	@rm $(MODDESTDIR)../backup_rtlwifi_driver.tar
endif
	@/sbin/depmod -a ${KVER}
	@echo "Please reboot your system"

config_r:
	@echo "make config"
	/bin/bash script/Configure script/config.in


.PHONY: modules clean

clean:
	#$(MAKE) -C $(KSRC) M=$(shell pwd) clean
	cd hal ; rm -fr */*/*/*.mod.c */*/*/*.mod */*/*/*.o */*/*/.*.cmd */*/*/*.ko
	cd hal ; rm -fr */*/*.mod.c */*/*.mod */*/*.o */*/.*.cmd */*/*.ko
	cd hal ; rm -fr */*.mod.c */*.mod */*.o */.*.cmd */*.ko
	cd hal ; rm -fr *.mod.c *.mod *.o .*.cmd *.ko
	cd core ; rm -fr */*.mod.c */*.mod */*.o */.*.cmd */*.ko
	cd core ; rm -fr *.mod.c *.mod *.o .*.cmd *.ko
	cd os_dep/linux ; rm -fr *.mod.c *.mod *.o .*.cmd *.ko
	cd os_dep ; rm -fr *.mod.c *.mod *.o .*.cmd *.ko
	cd platform ; rm -fr *.mod.c *.mod *.o .*.cmd *.ko
	cd rust ; rm -fr *.mod.c *.mod *.o .*.cmd *.ko *.rmeta 2>/dev/null || true
	rm -fr rust-core
	rm -fr rust-crypto
	rm -fr rust/crates/core/build rust/crates/crypto/build rust/crates/target
	rm -fr Module.symvers ; rm -fr Module.markers ; rm -fr modules.order
	rm -fr *.mod.c *.mod *.o .*.cmd *.ko *~
	rm -fr .tmp_versions
endif

# T21: expose ccflags-y for scripts/ci/check-rust-cfg-parity.sh (kbuild or standalone).
.PHONY: print-ccflags-y
print-ccflags-y:
	@echo '$(ccflags-y)'

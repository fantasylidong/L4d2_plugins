#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdktools>
#include <colors>

#define PLUGIN_VERSION "1.1.0"

enum
{
	CostAmmo           = 0,
	CostP220           = 50,
	CostMagnum         = 50,
	CostUzi            = 50,
	CostSilenced       = 50,
	CostMP5            = 50,
	CostChromeShotgun  = 50,
	CostPumpShotgun    = 50,
	CostM16            = 200,
	CostAK47           = 200,
	CostSCAR           = 200,
	CostSG552          = 200,
	CostHunting        = 200,
	CostMilitary       = 200,
	CostAuto           = 200,
	CostSPAS           = 200,
	CostScout          = 300,
	CostAWP            = 500,
	CostGrenadeLaunch  = 500,
	CostM60            = 500,
	CostAdren          = 300,
	CostPills          = 400,
	CostFirstAidKit    = 500,
	CostDefib          = 500,
	CostMolotov        = 250,
	CostPipeBomb       = 250,
	CostVomitJar       = 300,
	CostGascan         = 200,
	CostGnome          = 500
};

ConVar g_cvEnable;
ConVar g_cvStartPoints;
ConVar g_cvMaxPoints;
ConVar g_cvKillSIReward;
ConVar g_cvKillTankReward;
ConVar g_cvKillWitchReward;
ConVar g_cvFirstT1Free;
ConVar g_cvAllowBigGun;
ConVar g_cvAllowSpecial;
ConVar g_cvCooldown;
ConVar g_cvReturnBlood;

int g_iPoints[MAXPLAYERS + 1];
bool g_bFirstT1Available[MAXPLAYERS + 1];
float g_fNextBuyTime[MAXPLAYERS + 1];

public Plugin myinfo =
{
	name = "Shop Weapons Lite (轻量局内武器补给商店)",
	author = "东 (fantasylidong)",
	description = "零数据库、零外部插件依赖的局内 B 数武器/医疗/弹药快捷购买商店",
	version = PLUGIN_VERSION,
	url = "https://github.com/fantasylidong/L4d2_plugins"
};

public void OnPluginStart()
{
	CreateConVar("shop_weapons_lite_version", PLUGIN_VERSION, "Shop Weapons Lite Version", FCVAR_SPONLY | FCVAR_REPLICATED | FCVAR_DONTRECORD);

	g_cvEnable          = CreateConVar("shop_lite_enable", "1", "是否启用轻量局内武器商店 (0=关闭, 1=开启)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvStartPoints     = CreateConVar("shop_lite_start_points", "500", "每回合初始发放的 B 数额度", FCVAR_NONE, true, 0.0, true, 100000.0);
	g_cvMaxPoints       = CreateConVar("shop_lite_max_points", "2000", "局内 B 数累积上限", FCVAR_NONE, true, 0.0, true, 100000.0);
	g_cvKillSIReward    = CreateConVar("shop_lite_kill_si_reward", "0", "击杀普通特感奖励的 B 数 (0=固定回合预算不额外加分)", FCVAR_NONE, true, 0.0, true, 5000.0);
	g_cvKillTankReward  = CreateConVar("shop_lite_kill_tank_reward", "0", "击杀 Tank 奖励全队生还者的 B 数 (0=关闭)", FCVAR_NONE, true, 0.0, true, 10000.0);
	g_cvKillWitchReward = CreateConVar("shop_lite_kill_witch_reward", "0", "击杀 Witch 奖励击杀者的 B 数 (0=关闭)", FCVAR_NONE, true, 0.0, true, 5000.0);
	g_cvFirstT1Free     = CreateConVar("shop_lite_first_t1_free", "1", "每回合首次购买 T1 主/副武器是否免费白嫖 (0=关闭, 1=开启)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvAllowBigGun     = CreateConVar("shop_lite_allow_biggun", "1", "是否允许购买 T2 大枪 (步枪/连喷/狙击, 0=禁止, 1=允许)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvAllowSpecial    = CreateConVar("shop_lite_allow_special", "1", "允许大枪时是否开放 M60 与榴弹发射器 (0=禁止, 1=允许)", FCVAR_NONE, true, 0.0, true, 1.0);
	g_cvCooldown        = CreateConVar("shop_lite_cooldown", "0.0", "两次购买之间的冷却秒数 (0.0=无冷却)", FCVAR_NONE, true, 0.0, true, 120.0);
	g_cvReturnBlood     = CreateConVar("shop_lite_return_blood", "0", "击杀特感回复的实血点数 (0=关闭)", FCVAR_NONE, true, 0.0, true, 100.0);

	HookEvent("round_start", Event_RoundReset, EventHookMode_PostNoCopy);
	HookEvent("mission_lost", Event_RoundReset, EventHookMode_PostNoCopy);
	HookEvent("map_transition", Event_RoundReset, EventHookMode_PostNoCopy);
	HookEvent("player_death", Event_PlayerDeath, EventHookMode_Post);
	HookEvent("witch_killed", Event_WitchKilled, EventHookMode_Post);

	RegConsoleCmd("sm_buy", Cmd_BuyMenu, "打开局内武器补给购买菜单");
	RegConsoleCmd("sm_b", Cmd_BuyMenu, "打开局内武器补给购买菜单");
	RegConsoleCmd("sm_ammo", Cmd_BuyAmmo, "快速免费补充弹药");
	RegConsoleCmd("sm_pen", Cmd_BuyPen, "快速随机购买一代/二代单喷");
	RegConsoleCmd("sm_chr", Cmd_BuyChr, "快速购买二代铁喷");
	RegConsoleCmd("sm_pum", Cmd_BuyPum, "快速购买一代木喷");
	RegConsoleCmd("sm_smg", Cmd_BuySmg, "快速购买消音冲锋枪");
	RegConsoleCmd("sm_uzi", Cmd_BuyUzi, "快速购买 Uzi 冲锋枪");
	RegConsoleCmd("sm_mp5", Cmd_BuyMP5, "快速购买 MP5 冲锋枪");
	RegConsoleCmd("sm_pill", Cmd_BuyPill, "快速购买止痛药丸");
	RegConsoleCmd("sm_adren", Cmd_BuyAdren, "快速购买肾上腺素");
	RegConsoleCmd("sm_kit", Cmd_BuyKit, "快速购买急救包");
	RegConsoleCmd("sm_medkit", Cmd_BuyKit, "快速购买急救包");

	ResetAllClients();
}

public void OnMapStart()
{
	ResetAllClients();
}

public void OnClientPutInServer(int client)
{
	ResetSingleClient(client);
}

void ResetSingleClient(int client)
{
	if (client < 1 || client > MaxClients)
	{
		return;
	}
	g_iPoints[client] = g_cvStartPoints != null ? g_cvStartPoints.IntValue : 500;
	g_bFirstT1Available[client] = (g_cvFirstT1Free == null) ? true : g_cvFirstT1Free.BoolValue;
	g_fNextBuyTime[client] = 0.0;
}

void ResetAllClients()
{
	for (int i = 1; i <= MaxClients; i++)
	{
		ResetSingleClient(i);
	}
}

bool IsValidSurvivorAlive(int client, bool notify = false)
{
	if (client < 1 || client > MaxClients || !IsClientInGame(client) || IsFakeClient(client))
	{
		return false;
	}
	if (!g_cvEnable.BoolValue)
	{
		if (notify)
		{
			CPrintToChat(client, "{olive}[商店]{default} 当前服务器已关闭局内商店。");
		}
		return false;
	}
	if (GetClientTeam(client) != 2 || !IsPlayerAlive(client))
	{
		if (notify)
		{
			CPrintToChat(client, "{olive}[商店]{default} 只有存活的生还者才能使用购买功能。");
		}
		return false;
	}
	return true;
}

void AddClientPointsClamped(int client, int delta)
{
	if (delta <= 0 || client < 1 || client > MaxClients)
	{
		return;
	}
	int cap = g_cvMaxPoints.IntValue;
	int updated = g_iPoints[client] + delta;
	if (cap > 0 && updated > cap)
	{
		updated = cap;
	}
	g_iPoints[client] = updated;
}

public void Event_RoundReset(Event event, const char[] name, bool dontBroadcast)
{
	ResetAllClients();
}

public void Event_PlayerDeath(Event event, const char[] name, bool dontBroadcast)
{
	int victim = GetClientOfUserId(event.GetInt("userid"));
	int attacker = GetClientOfUserId(event.GetInt("attacker"));

	if (victim < 1 || victim > MaxClients || !IsClientInGame(victim) || GetClientTeam(victim) != 3)
	{
		return;
	}

	int zClass = GetEntProp(victim, Prop_Send, "m_zombieClass");
	if (zClass == 8)
	{
		int tankReward = g_cvKillTankReward.IntValue;
		if (tankReward > 0)
		{
			for (int i = 1; i <= MaxClients; i++)
			{
				if (IsClientInGame(i) && !IsFakeClient(i) && GetClientTeam(i) == 2)
				{
					AddClientPointsClamped(i, tankReward);
				}
			}
			CPrintToChatAll("{olive}[商店]{default} 击杀 Tank！全队生还者获得 {green}+%d{default} B数。", tankReward);
		}
	}
	else if (attacker >= 1 && attacker <= MaxClients && IsClientInGame(attacker) && !IsFakeClient(attacker) && GetClientTeam(attacker) == 2)
	{
		int siReward = g_cvKillSIReward.IntValue;
		if (siReward > 0)
		{
			AddClientPointsClamped(attacker, siReward);
		}
	}

	int healAmount = g_cvReturnBlood.IntValue;
	if (healAmount > 0 && attacker >= 1 && attacker <= MaxClients && IsClientInGame(attacker) && GetClientTeam(attacker) == 2 && IsPlayerAlive(attacker))
	{
		if (GetEntProp(attacker, Prop_Send, "m_isIncapacitated") == 0)
		{
			int maxHp = GetEntProp(attacker, Prop_Data, "m_iMaxHealth");
			if (maxHp <= 0)
			{
				maxHp = 100;
			}
			int curHp = GetEntProp(attacker, Prop_Send, "m_iHealth");
			int nextHp = curHp + healAmount;
			if (nextHp > maxHp)
			{
				nextHp = maxHp;
			}
			if (nextHp > curHp)
			{
				SetEntProp(attacker, Prop_Send, "m_iHealth", nextHp);
			}
		}
	}
}

public void Event_WitchKilled(Event event, const char[] name, bool dontBroadcast)
{
	int witchReward = g_cvKillWitchReward.IntValue;
	if (witchReward <= 0)
	{
		return;
	}
	int attacker = GetClientOfUserId(event.GetInt("userid"));
	if (attacker >= 1 && attacker <= MaxClients && IsClientInGame(attacker) && !IsFakeClient(attacker) && GetClientTeam(attacker) == 2)
	{
		AddClientPointsClamped(attacker, witchReward);
		CPrintToChat(attacker, "{olive}[商店]{default} 击杀 Witch 获得 {green}+%d{default} B数（当前：%d）。", witchReward, g_iPoints[attacker]);
	}
}

void GiveItemClean(int client, const char[] itemName)
{
	int flags = GetCommandFlags("give");
	SetCommandFlags("give", flags & ~FCVAR_CHEAT);
	FakeClientCommand(client, "give %s", itemName);
	SetCommandFlags("give", flags);
}

bool TryPurchaseItem(int client, const char[] itemEntity, const char[] displayName, int baseCost, bool eligibleFirstFree, bool announceAll = true)
{
	if (!IsValidSurvivorAlive(client, true))
	{
		return false;
	}

	float now = GetGameTime();
	if (g_fNextBuyTime[client] > now)
	{
		CPrintToChat(client, "{olive}[商店]{default} 购买冷却中，请等待 {lightgreen}%.1f{default} 秒。", g_fNextBuyTime[client] - now);
		return false;
	}

	bool useFree = eligibleFirstFree && g_bFirstT1Available[client] && g_cvFirstT1Free.BoolValue;
	int finalCost = useFree ? 0 : baseCost;

	if (g_iPoints[client] < finalCost)
	{
		CPrintToChat(client, "{olive}[商店]{default} B数不足！购买 {lightgreen}%s{default} 需要 {green}%d{default} B数，你当前只有 {red}%d{default} B数。", displayName, finalCost, g_iPoints[client]);
		return false;
	}

	g_iPoints[client] -= finalCost;
	if (useFree)
	{
		g_bFirstT1Available[client] = false;
	}

	float cd = g_cvCooldown.FloatValue;
	if (cd > 0.0)
	{
		g_fNextBuyTime[client] = now + cd;
	}

	GiveItemClean(client, itemEntity);

	if (useFree)
	{
		if (announceAll)
		{
			CPrintToChatAll("{olive}[商店]{default} {lightgreen}%N{default} 首次免费白嫖了 {green}%s{default}（剩余 %d B数）。", client, displayName, g_iPoints[client]);
		}
		else
		{
			CPrintToChat(client, "{olive}[商店]{default} 首次免费领取了 {green}%s{default}（剩余 %d B数）。", displayName, g_iPoints[client]);
		}
	}
	else if (finalCost == 0)
	{
		CPrintToChat(client, "{olive}[商店]{default} 已免费补充 {green}%s{default}（当前 %d B数）。", displayName, g_iPoints[client]);
	}
	else if (announceAll)
	{
		CPrintToChatAll("{olive}[商店]{default} {lightgreen}%N{default} 花费 {green}%d{default} B数购买了 {green}%s{default}（剩余 %d B数）。", client, finalCost, displayName, g_iPoints[client]);
	}
	else
	{
		CPrintToChat(client, "{olive}[商店]{default} 花费 {green}%d{default} B数购买了 {green}%s{default}（剩余 %d B数）。", finalCost, displayName, g_iPoints[client]);
	}
	return true;
}

public Action Cmd_BuyMenu(int client, int args)
{
	if (IsValidSurvivorAlive(client, true))
	{
		ShowMainShopMenu(client);
	}
	return Plugin_Handled;
}

public Action Cmd_BuyAmmo(int client, int args)
{
	TryPurchaseItem(client, "ammo", "主武器弹药", CostAmmo, false, false);
	return Plugin_Handled;
}

public Action Cmd_BuyPen(int client, int args)
{
	if (GetRandomInt(0, 1) == 0)
	{
		TryPurchaseItem(client, "pumpshotgun", "一代木喷", CostPumpShotgun, true);
	}
	else
	{
		TryPurchaseItem(client, "shotgun_chrome", "二代铁喷", CostChromeShotgun, true);
	}
	return Plugin_Handled;
}

public Action Cmd_BuyChr(int client, int args)
{
	TryPurchaseItem(client, "shotgun_chrome", "二代铁喷", CostChromeShotgun, true);
	return Plugin_Handled;
}

public Action Cmd_BuyPum(int client, int args)
{
	TryPurchaseItem(client, "pumpshotgun", "一代木喷", CostPumpShotgun, true);
	return Plugin_Handled;
}

public Action Cmd_BuySmg(int client, int args)
{
	TryPurchaseItem(client, "smg_silenced", "消音SMG", CostSilenced, true);
	return Plugin_Handled;
}

public Action Cmd_BuyUzi(int client, int args)
{
	TryPurchaseItem(client, "smg", "Uzi冲锋枪", CostUzi, true);
	return Plugin_Handled;
}

public Action Cmd_BuyMP5(int client, int args)
{
	TryPurchaseItem(client, "smg_mp5", "MP5冲锋枪", CostMP5, true);
	return Plugin_Handled;
}

public Action Cmd_BuyPill(int client, int args)
{
	TryPurchaseItem(client, "pain_pills", "止痛药丸", CostPills, false);
	return Plugin_Handled;
}

public Action Cmd_BuyAdren(int client, int args)
{
	TryPurchaseItem(client, "adrenaline", "肾上腺素", CostAdren, false);
	return Plugin_Handled;
}

public Action Cmd_BuyKit(int client, int args)
{
	TryPurchaseItem(client, "first_aid_kit", "急救包", CostFirstAidKit, false);
	return Plugin_Handled;
}

void ShowMainShopMenu(int client)
{
	Menu menu = new Menu(MenuHandler_Main);
	menu.SetTitle("☆☆ 轻量武器补给商店 ☆☆\n当前B数：%d%s\n————————————",
		g_iPoints[client],
		(g_bFirstT1Available[client] && g_cvFirstT1Free.BoolValue) ? " (首把T1免费)" : "");

	menu.AddItem("t1", "T1 冲锋枪 / 单喷 / 副武器");
	if (g_cvAllowBigGun.BoolValue)
	{
		menu.AddItem("t2", "T2 步枪 / 连喷 / 狙击 / 重武");
	}
	menu.AddItem("meds", "医疗药品 / 投掷物 / 道具");
	menu.AddItem("ammo", "免费补充弹药 (0 B数)");
	menu.Display(client, 20);
}

public int MenuHandler_Main(Menu menu, MenuAction action, int client, int item)
{
	if (action == MenuAction_Select)
	{
		char key[16];
		menu.GetItem(item, key, sizeof(key));
		if (StrEqual(key, "t1"))
		{
			ShowT1Menu(client);
		}
		else if (StrEqual(key, "t2"))
		{
			ShowT2Menu(client);
		}
		else if (StrEqual(key, "meds"))
		{
			ShowSupplyMenu(client);
		}
		else if (StrEqual(key, "ammo"))
		{
			TryPurchaseItem(client, "ammo", "主武器弹药", CostAmmo, false, false);
		}
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}

void FormatMenuCostLabel(int client, char[] buf, int maxlen, const char[] label, int cost, bool t1FreeEligible)
{
	int shown = (t1FreeEligible && g_bFirstT1Available[client] && g_cvFirstT1Free.BoolValue) ? 0 : cost;
	FormatEx(buf, maxlen, "%s (%d B数)", label, shown);
}

void ShowT1Menu(int client)
{
	Menu menu = new Menu(MenuHandler_WeaponBuy);
	menu.SetTitle("T1 武器与副武器 | 当前B数：%d\n————————————", g_iPoints[client]);

	char line[64];
	FormatMenuCostLabel(client, line, sizeof(line), "一代木喷 (!pum)", CostPumpShotgun, true);
	menu.AddItem("pumpshotgun|一代木喷|50|1", line);

	FormatMenuCostLabel(client, line, sizeof(line), "二代铁喷 (!chr)", CostChromeShotgun, true);
	menu.AddItem("shotgun_chrome|二代铁喷|50|1", line);

	FormatMenuCostLabel(client, line, sizeof(line), "消音SMG (!smg)", CostSilenced, true);
	menu.AddItem("smg_silenced|消音SMG|50|1", line);

	FormatMenuCostLabel(client, line, sizeof(line), "Uzi冲锋枪 (!uzi)", CostUzi, true);
	menu.AddItem("smg|Uzi冲锋枪|50|1", line);

	FormatMenuCostLabel(client, line, sizeof(line), "MP5冲锋枪 (!mp5)", CostMP5, true);
	menu.AddItem("smg_mp5|MP5冲锋枪|50|1", line);

	FormatMenuCostLabel(client, line, sizeof(line), "马格南沙漠之鹰", CostMagnum, true);
	menu.AddItem("pistol_magnum|马格南手枪|50|1", line);

	FormatMenuCostLabel(client, line, sizeof(line), "普通小手枪", CostP220, true);
	menu.AddItem("pistol|普通小手枪|50|1", line);

	menu.AddItem("katana|武士刀|50|1", "武士刀 (50 B数)");
	menu.AddItem("fireaxe|消防斧|50|1", "消防斧 (50 B数)");
	menu.AddItem("machete|砍刀|50|1", "砍刀 (50 B数)");

	menu.ExitBackButton = true;
	menu.Display(client, 20);
}

void ShowT2Menu(int client)
{
	if (!g_cvAllowBigGun.BoolValue)
	{
		CPrintToChat(client, "{olive}[商店]{default} 当前服务器未开放大枪购买。");
		return;
	}

	Menu menu = new Menu(MenuHandler_WeaponBuy);
	menu.SetTitle("T2 主武器 | 当前B数：%d\n————————————", g_iPoints[client]);

	menu.AddItem("autoshotgun|一代连喷|200|0", "一代连喷 (200 B数)");
	menu.AddItem("shotgun_spas|二代连喷|200|0", "二代连喷 (200 B数)");
	menu.AddItem("rifle_ak47|AK47步枪|200|0", "AK47步枪 (200 B数)");
	menu.AddItem("rifle|M16步枪|200|0", "M16步枪 (200 B数)");
	menu.AddItem("rifle_desert|SCAR步枪|200|0", "SCAR步枪 (200 B数)");
	menu.AddItem("rifle_sg552|SG552步枪|200|0", "SG552步枪 (200 B数)");
	menu.AddItem("hunting_rifle|一代连狙|200|0", "一代连狙 (200 B数)");
	menu.AddItem("sniper_military|二代连狙|200|0", "二代连狙 (200 B数)");
	menu.AddItem("sniper_scout|鸟狙|300|0", "鸟狙 Scout (300 B数)");
	menu.AddItem("sniper_awp|AWP大狙|500|0", "AWP大狙 (500 B数)");

	if (g_cvAllowSpecial.BoolValue)
	{
		menu.AddItem("rifle_m60|M60机枪|500|0", "M60重机枪 (500 B数)");
		menu.AddItem("grenade_launcher|榴弹发射器|500|0", "榴弹发射器 (500 B数)");
	}

	menu.ExitBackButton = true;
	menu.Display(client, 20);
}

void ShowSupplyMenu(int client)
{
	Menu menu = new Menu(MenuHandler_WeaponBuy);
	menu.SetTitle("医疗补给与投掷物 | 当前B数：%d\n————————————", g_iPoints[client]);

	menu.AddItem("pain_pills|止痛药丸|400|0", "止痛药丸 (!pill, 400 B数)");
	menu.AddItem("adrenaline|肾上腺素|300|0", "肾上腺素 (!adren, 300 B数)");
	menu.AddItem("first_aid_kit|急救包|500|0", "急救包 (!kit, 500 B数)");
	menu.AddItem("defibrillator|电击除颤器|500|0", "电击除颤器 (500 B数)");
	menu.AddItem("molotov|燃烧瓶|250|0", "燃烧瓶 (250 B数)");
	menu.AddItem("pipe_bomb|土制炸弹|250|0", "土制炸弹 (250 B数)");
	menu.AddItem("vomitjar|胆汁瓶|300|0", "胆汁瓶 (300 B数)");
	menu.AddItem("gascan|汽油桶|200|0", "汽油桶 (200 B数)");
	menu.AddItem("weapon_gnome|治疗小侏儒|500|0", "治疗小侏儒 (500 B数)");

	menu.ExitBackButton = true;
	menu.Display(client, 20);
}

public int MenuHandler_WeaponBuy(Menu menu, MenuAction action, int client, int item)
{
	if (action == MenuAction_Select)
	{
		char info[96];
		menu.GetItem(item, info, sizeof(info));

		char parts[4][32];
		if (ExplodeString(info, "|", parts, sizeof(parts), sizeof(parts[])) == 4)
		{
			int cost = StringToInt(parts[2]);
			bool t1Eligible = StringToInt(parts[3]) != 0;
			if (!t1Eligible && cost >= 200 && !g_cvAllowBigGun.BoolValue && (StrContains(parts[0], "rifle") == 0 || StrContains(parts[0], "sniper") == 0 || StrContains(parts[0], "shotgun_spas") == 0 || StrContains(parts[0], "autoshotgun") == 0 || StrContains(parts[0], "grenade_launcher") == 0))
			{
				CPrintToChat(client, "{olive}[商店]{default} 当前服务器未开放大枪购买。");
				return 0;
			}
			TryPurchaseItem(client, parts[0], parts[1], cost, t1Eligible);
		}
	}
	else if (action == MenuAction_Cancel && item == MenuCancel_ExitBack)
	{
		if (IsValidSurvivorAlive(client, false))
		{
			ShowMainShopMenu(client);
		}
	}
	else if (action == MenuAction_End)
	{
		delete menu;
	}
	return 0;
}

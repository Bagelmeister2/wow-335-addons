/*
 * mod-azeroth-flying: flying mounts in Kalimdor and the Eastern Kingdoms.
 *
 * Flying mounts and flight forms work only in areas that AreaTable.dbc marks as
 * flyable (flag 0x400). This module sets that mark for every area of maps 0 and 1
 * in the server's memory; no file is changed. The client has its own copy of the
 * file and refuses the cast first, so players need the patch that
 * tools/flying/make_client_patch.py makes.
 *
 * Who may fly there is decided here: a minimum level, and Expert Riding or better.
 */

#include "Config.h"
#include "DBCStores.h"
#include "Log.h"
#include "Player.h"
#include "PlayerScript.h"
#include "SpellInfo.h"
#include "SpellMgr.h"
#include "SpellScript.h"
#include "SpellScriptLoader.h"
#include "WorldScript.h"

#include <array>

namespace
{
    constexpr uint32 EXPERT_RIDING = 34090;
    constexpr uint32 ARTISAN_RIDING = 34091;
    constexpr uint32 ARTISAN_SKILL = 300;

    struct Settings
    {
        bool enable = true;
        bool easternKingdoms = true;
        bool kalimdor = true;
        uint8 minLevel = 60;
        bool needRiding = true;
    } settings;

    bool IsOldWorld(uint32 mapId)
    {
        return mapId == MAP_EASTERN_KINGDOMS || mapId == MAP_KALIMDOR;
    }

    bool MayFlyHere(Player const* player, uint32 mapId)
    {
        if (!settings.enable)
            return false;

        if (mapId == MAP_EASTERN_KINGDOMS ? !settings.easternKingdoms : !settings.kalimdor)
            return false;

        if (player->GetLevel() < settings.minLevel)
            return false;

        return !settings.needRiding || player->HasSpell(EXPERT_RIDING) || player->HasSpell(ARTISAN_RIDING);
    }

    void MarkAreas()
    {
        uint32 count = 0;
        for (uint32 i = 0; i < sAreaTableStore.GetNumRows(); ++i)
        {
            // The core changes this table the same way in SpellMgr::LoadSpellInfoCorrections.
            AreaTableEntry* area = const_cast<AreaTableEntry*>(sAreaTableStore.LookupEntry(i));
            if (area && IsOldWorld(area->mapid) && !area->IsFlyable())
            {
                area->flags |= AREA_FLAG_OUTLAND;
                ++count;
            }
        }

        if (count)
            LOG_INFO("server.loading", ">> mod-azeroth-flying: {} areas of Kalimdor and the Eastern Kingdoms are open to flying", count);
    }
}

class AzerothFlyingWorld : public WorldScript
{
public:
    AzerothFlyingWorld() : WorldScript("AzerothFlyingWorld", { WORLDHOOK_ON_AFTER_CONFIG_LOAD, WORLDHOOK_ON_BEFORE_WORLD_INITIALIZED }) { }

    void OnAfterConfigLoad(bool reload) override
    {
        settings.enable = sConfigMgr->GetOption<bool>("AzerothFlying.Enable", true);
        settings.easternKingdoms = sConfigMgr->GetOption<bool>("AzerothFlying.EasternKingdoms", true);
        settings.kalimdor = sConfigMgr->GetOption<bool>("AzerothFlying.Kalimdor", true);
        settings.minLevel = sConfigMgr->GetOption<uint8>("AzerothFlying.MinLevel", 60);
        settings.needRiding = sConfigMgr->GetOption<bool>("AzerothFlying.RequireExpertRiding", true);

        // Turned on with .reload config. At startup the area table is not loaded yet.
        if (reload && settings.enable)
            MarkAreas();
    }

    void OnBeforeWorldInitialized() override
    {
        if (settings.enable)
            MarkAreas();
    }
};

class AzerothFlyingPlayer : public PlayerScript
{
public:
    AzerothFlyingPlayer() : PlayerScript("AzerothFlyingPlayer", { PLAYERHOOK_ON_CAN_PLAYER_FLY_IN_ZONE }) { }

    // Asked when a flying mount or flight form is cast, and again at every new area.
    bool OnPlayerCanFlyInZone(Player* player, uint32 mapId, uint32 /*zoneId*/, SpellInfo const* /*bySpell*/) override
    {
        return !IsOldWorld(mapId) || MayFlyHere(player, mapId);
    }
};

// Some mounts pick a ground or a flying version in the core's spell_gen_mount, which
// knows only Outland and Northrend. This runs after it and takes the flying version.
class spell_azeroth_flying_mount : public SpellScript
{
    PrepareSpellScript(spell_azeroth_flying_mount);

    struct Versions
    {
        uint32 mount;
        uint32 slow;        // 150% flying
        uint32 fast;        // 280%
        uint32 fastest;     // 310%, for those who own such a mount
    };

    // The spells of spell_gen_mount in spell_generic.cpp.
    static constexpr std::array<Versions, 8> MOUNTS =
    {{
        { 47977, 42667, 42668, 0 },         // Magic Broom
        { 48025, 51617, 48023, 0 },         // Headless Horseman's Mount
        { 54729, 54726, 54727, 0 },         // Winged Steed of the Ebon Blade
        { 71342, 71346, 71347, 0 },         // Big Love Rocket
        { 72286, 72283, 72284, 0 },         // Invincible
        { 74856, 74854, 74855, 0 },         // Blazing Hippogryph
        { 75614, 75617, 75618, 76153 },     // Celestial Steed
        { 75973, 75957, 75972, 76154 },     // X-53 Touring Rocket
    }};

    void TakeOff()
    {
        Player* player = GetHitPlayer();
        if (!player || !IsOldWorld(player->GetMapId()) || !MayFlyHere(player, player->GetMapId()))
            return;

        uint32 const skill = player->GetBaseSkillValue(SKILL_RIDING);
        if (skill < 225)
            return;

        AreaTableEntry const* area = sAreaTableStore.LookupEntry(player->GetAreaId());
        if (!area || !area->IsFlyable() || (area->flags & AREA_FLAG_NO_FLY_ZONE))
            return;

        for (Versions const& entry : MOUNTS)
        {
            if (entry.mount != GetSpellInfo()->Id)
                continue;

            uint32 version = entry.slow;
            if (skill >= ARTISAN_SKILL)
                version = entry.fastest && player->Has310Flyer(false) ? entry.fastest : entry.fast;

            if (!sSpellMgr->GetSpellInfo(version))
                return;

            // As in spell_gen_mount: the pet would otherwise be called back between the two mounts.
            uint32 const petNumber = player->GetTemporaryUnsummonedPetNumber();
            player->SetTemporaryUnsummonedPetNumber(0);
            player->RemoveAurasByType(SPELL_AURA_MOUNTED);
            player->CastSpell(player, version, true);
            if (petNumber)
                player->SetTemporaryUnsummonedPetNumber(petNumber);
            return;
        }
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_azeroth_flying_mount::TakeOff);
    }
};

void AddAzerothFlyingScripts()
{
    new AzerothFlyingWorld();
    new AzerothFlyingPlayer();
    RegisterSpellScript(spell_azeroth_flying_mount);
}

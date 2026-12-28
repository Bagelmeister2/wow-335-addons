/*
 * mod-dungeon-pin: sends exact dungeon positions to the DungeonPin addon.
 *
 * The client reports no position in instances it has no map for. The addon asks
 * for updates by whispering "DPIN\tHELLO" to itself as an addon message; this
 * module intercepts that and answers with addon messages:
 *
 *   P;map;x;y;z                    the player's own position
 *   G;name,x,y,z;name,x,y,z;...    group members in the same instance
 *
 * Players who never ask are never sent anything.
 */

#include "Chat.h"
#include "Config.h"
#include "DataMap.h"
#include "Map.h"
#include "Player.h"
#include "ScriptMgr.h"
#include "StringFormat.h"
#include "WorldPacket.h"
#include "WorldSession.h"

#include <algorithm>
#include <cmath>
#include <string>

namespace
{
    std::string const PREFIX = "DPIN\t";
    std::string const STATE_KEY = "mod-dungeon-pin";
    constexpr std::size_t MAX_MESSAGE = 240;    // the client accepts 255 bytes in total
    constexpr uint32 KEEPALIVE_MS = 1000;       // resend this often while standing still
    constexpr float MIN_MOVE = 0.1f;            // yards

    struct Settings
    {
        bool enable = true;
        bool showGroup = true;
        uint32 updateInterval = 200;
        uint32 groupInterval = 1000;
    } settings;

    // Kept on the player, so it needs no locking and vanishes at logout.
    struct Subscription : public DataMap::Base
    {
        uint32 sinceOwn = KEEPALIVE_MS;
        uint32 sinceGroup = 0;
        uint32 mapId = 0;
        float x = 0.0f;
        float y = 0.0f;
        float z = 0.0f;
    };

    void Send(Player* player, std::string const& body)
    {
        WorldPacket data;
        ChatHandler::BuildChatPacket(data, CHAT_MSG_WHISPER, LANG_ADDON, player, player, PREFIX + body);
        player->SendDirectMessage(&data);
    }

    void SendOwn(Player* player, Subscription& sub)
    {
        sub.sinceOwn = 0;
        sub.mapId = player->GetMapId();
        sub.x = player->GetPositionX();
        sub.y = player->GetPositionY();
        sub.z = player->GetPositionZ();
        Send(player, Acore::StringFormat("P;{};{:.1f};{:.1f};{:.1f}", sub.mapId, sub.x, sub.y, sub.z));
    }

    // Walks this instance's own player list, so no other map's data is touched.
    void SendGroup(Player* player, Map* map)
    {
        if (!player->GetGroup())
            return;

        std::string body = "G";
        for (auto const& ref : map->GetPlayers())
        {
            Player* member = ref.GetSource();
            if (!member || member == player || !player->IsInSameRaidWith(member))
                continue;

            std::string entry = Acore::StringFormat(";{},{:.1f},{:.1f},{:.1f}", member->GetName(),
                member->GetPositionX(), member->GetPositionY(), member->GetPositionZ());

            if (body.size() + entry.size() > MAX_MESSAGE)
            {
                Send(player, body);
                body = "G";
            }
            body += entry;
        }

        if (body.size() > 1)
            Send(player, body);
    }
}

class DungeonPinWorldScript : public WorldScript
{
public:
    DungeonPinWorldScript() : WorldScript("DungeonPinWorldScript", { WORLDHOOK_ON_AFTER_CONFIG_LOAD }) { }

    void OnAfterConfigLoad(bool /*reload*/) override
    {
        settings.enable = sConfigMgr->GetOption<bool>("DungeonPin.Enable", true);
        settings.showGroup = sConfigMgr->GetOption<bool>("DungeonPin.ShowGroup", true);
        settings.updateInterval = std::max<uint32>(100, sConfigMgr->GetOption<uint32>("DungeonPin.UpdateInterval", 200));
        settings.groupInterval = std::max<uint32>(500, sConfigMgr->GetOption<uint32>("DungeonPin.GroupInterval", 1000));
    }
};

class DungeonPinPlayerScript : public PlayerScript
{
public:
    DungeonPinPlayerScript() : PlayerScript("DungeonPinPlayerScript",
        { PLAYERHOOK_ON_UPDATE, PLAYERHOOK_CAN_PLAYER_USE_PRIVATE_CHAT }) { }

    using PlayerScript::OnPlayerCanUseChat;

    bool OnPlayerCanUseChat(Player* player, uint32 type, uint32 language, std::string& msg, Player* receiver) override
    {
        if (language != LANG_ADDON || type != CHAT_MSG_WHISPER || receiver != player || !msg.starts_with(PREFIX))
            return true;

        std::string const command = msg.substr(PREFIX.size());
        if (command == "HELLO" && settings.enable)
            player->CustomData.Set(STATE_KEY, new Subscription());
        else if (command == "BYE")
            player->CustomData.Erase(STATE_KEY);

        return false;  // handled here; do not echo it back
    }

    void OnPlayerUpdate(Player* player, uint32 diff) override
    {
        if (!settings.enable)
            return;

        Subscription* sub = player->CustomData.Get<Subscription>(STATE_KEY);
        if (!sub || !player->IsInWorld())
            return;

        Map* map = player->GetMap();
        if (!map->IsDungeon())  // true for raids as well
            return;

        sub->sinceOwn += diff;
        if (sub->sinceOwn >= settings.updateInterval)
        {
            bool const moved = sub->mapId != player->GetMapId()
                || std::fabs(sub->x - player->GetPositionX()) > MIN_MOVE
                || std::fabs(sub->y - player->GetPositionY()) > MIN_MOVE
                || std::fabs(sub->z - player->GetPositionZ()) > MIN_MOVE;

            if (moved || sub->sinceOwn >= KEEPALIVE_MS)
                SendOwn(player, *sub);
        }

        if (!settings.showGroup)
            return;

        sub->sinceGroup += diff;
        if (sub->sinceGroup >= settings.groupInterval)
        {
            sub->sinceGroup = 0;
            SendGroup(player, map);
        }
    }
};

void AddDungeonPinScripts()
{
    new DungeonPinWorldScript();
    new DungeonPinPlayerScript();
}

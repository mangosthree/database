-- SPDX-License-Identifier: GPL-3.0-or-later
--
-- MaNGOS is a full featured server for World of Warcraft, supporting
-- the following clients: 1.12.x, 2.4.3, 3.3.5a, 4.3.4a and 5.4.8
--
-- Copyright (C) 2005-2026 MaNGOS <https://www.getmangos.eu>
--
-- This program is free software: you can redistribute it and/or modify
-- it under the terms of the GNU General Public License as published by
-- the Free Software Foundation, either version 3 of the License, or
-- (at your option) any later version.
--
-- This program is distributed in the hope that it will be useful,
-- but WITHOUT ANY WARRANTY; without even the implied warranty of
-- MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
-- GNU General Public License for more details.
--
-- You should have received a copy of the GNU General Public License
-- along with this program. If not, see <https://www.gnu.org/licenses/>.
--
-- World of Warcraft, and all World of Warcraft or Warcraft art, images,
-- and lore are copyrighted by Blizzard Entertainment, Inc.

-- ----------------------------------------------------------------
-- This is an attempt to create a full transactional MaNGOS update
-- Now compatible with newer MySql Databases (v1.5)
-- ----------------------------------------------------------------
DROP PROCEDURE IF EXISTS `update_mangos`;

DELIMITER $$

CREATE DEFINER=`root`@`localhost` PROCEDURE `update_mangos`()
BEGIN
    DECLARE bRollback BOOL  DEFAULT FALSE ;
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION SET `bRollback` = TRUE;

    -- Current Values (TODO - must be a better way to do this)
    SET @cCurVersion := (SELECT `version` FROM `db_version`
        ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cCurStructure := (SELECT `structure` FROM `db_version`
        ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cCurContent := (SELECT `content` FROM `db_version`
        ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);

    -- Expected Values
    SET @cOldVersion = '22';
    SET @cOldStructure = '10';
    SET @cOldContent = '006';
    SET @cOldDescription = 'Baradin_Hold';

    -- New Values
    SET @cNewVersion = '22';
    SET @cNewStructure = '10';
    SET @cNewContent = '007';
                            -- DESCRIPTION IS 30 Characters MAX
    SET @cNewDescription = 'Feast_of_Winter_Veil';

                        -- COMMENT is 150 Characters MAX
    SET @cNewComment = 'Feast of Winter Veil: 4.3 Greench and Metzen rescue, You''re a Mean One quest data, removed quests and quest givers, stray spawns';

    -- Evaluate all settings
    SET @cCurResult := (SELECT `description` FROM `db_version`
        ORDER BY `version` DESC, `structure` DESC, `content` DESC LIMIT 0,1);
    SET @cOldResult := (SELECT `description` FROM `db_version`
        WHERE `version` = @cOldVersion
          AND `structure` = @cOldStructure
          AND `content` = @cOldContent);
    SET @cNewResult := (SELECT `description` FROM `db_version`
        WHERE `version` = @cNewVersion
          AND `structure` = @cNewStructure
          AND `content` = @cNewContent);

    IF (@cCurVersion = @cOldVersion
        AND @cCurStructure = @cOldStructure
        AND @cCurContent = @cOldContent
        AND @cCurResult = @cOldResult
        AND @cOldResult = @cOldDescription) THEN
        -- APPLY UPDATE
        START TRANSACTION;
        -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -
        -- -- PLACE UPDATE SQL BELOW -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
        -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -

        -- Feast of Winter Veil (game event 2) as it ran in 4.3.4.
        -- Sources: Wowhead captures from the 2011 and 2012 events on
        -- web.archive.org, Warcraft Wiki (Metzen the Reindeer, The Abominable
        -- Greench), TrinityCore sniff data, TrinityCore 4.3.4 (The Cataclysm
        -- Preservation Project) and AllTheThings; see the pull request.

        -- ----------------------------------------------------------------
        -- Growless Cave, Hillsbrad Foothills: the Abominable Greench
        -- ----------------------------------------------------------------

        -- Spawns that do not belong:
        -- * 13602, the pre-4.3 Greench, still spawned six times;
        -- * 354289, a second Metzen already standing at the rescue spot;
        -- * 354285, 354286, 354568, 354569: the Greench's Nasty and Wicked
        --   Little Helpers, floating in mid-air (they ride him, see below);
        -- * 354290, 354571, 354573 (Strange Snowman 54523) and 354291,
        --   354572 (Winter Veil Tree 54519): what he throws in combat.
        -- Leftovers of the removed quest Metzen the Reindeer (8746/8762):
        -- * 125586, Metzen in Tanaris (4.3 Wowhead maps him only in Hillsbrad);
        -- * the Southsea Kidnappers (5) and the Dark Iron Kidnapper that
        --   held him there.
        -- Ironforge: 353780 is a second Greatfather Winter standing inside
        -- 354296, which sits in Greatfather Winter's Chair.
        DELETE FROM `creature` WHERE `guid` IN (13752, 82719, 82722, 82723, 83031, 83035, 354289, 354285, 354286, 354568, 354569,
            354290, 354571, 354573, 354291, 354572, 125586, 61613, 62088, 65343, 65344, 68614, 52634, 353780);
        DELETE FROM `creature_addon` WHERE `guid` IN (13752, 82719, 82722, 82723, 83031, 83035, 354289, 354285, 354286, 354568, 354569,
            354290, 354571, 354573, 354291, 354572, 125586, 61613, 62088, 65343, 65344, 68614, 52634, 353780);
        DELETE FROM `creature_movement` WHERE `id` IN (13752, 82719, 82722, 82723, 83031, 83035, 354289, 354285, 354286, 354568, 354569,
            354290, 354571, 354573, 354291, 354572, 125586, 61613, 62088, 65343, 65344, 68614, 52634, 353780);
        DELETE FROM `game_event_creature` WHERE `guid` IN (13752, 82719, 82722, 82723, 83031, 83035, 354289, 354285, 354286, 354568, 354569,
            354290, 354571, 354573, 354291, 354572, 125586, 61613, 62088, 65343, 65344, 68614, 52634, 353780);
        DELETE FROM `pool_creature` WHERE `guid` IN (13752, 82719, 82722, 82723, 83031, 83035, 354289, 354285, 354286, 354568, 354569,
            354290, 354571, 354573, 354291, 354572, 125586, 61613, 62088, 65343, 65344, 68614, 52634, 353780);
        DELETE FROM `creature_linking` WHERE `guid` IN (13752, 82719, 82722, 82723, 83031, 83035, 354289, 354285, 354286, 354568, 354569,
            354290, 354571, 354573, 354291, 354572, 125586, 61613, 62088, 65343, 65344, 68614, 52634, 353780)
            OR `master_guid` IN (13752, 82719, 82722, 82723, 83031, 83035, 354289, 354285, 354286, 354568, 354569,
            354290, 354571, 354573, 354291, 354572, 125586, 61613, 62088, 65343, 65344, 68614, 52634, 353780);

        -- The Greench (vehicle 949) carries his two helpers. In combat the
        -- Nasty Little Helper (seat 0) throws Strange Snowmen and the Wicked
        -- Little Helper (seat 1) Winter Veil Trees at a random player.
        DELETE FROM `vehicle_accessory` WHERE `vehicle_entry` = 54499;
        INSERT INTO `vehicle_accessory` (`vehicle_entry`, `seat`, `accessory_entry`, `comment`) VALUES
        (54499, 0, 54509, 'The Abominable Greench - Nasty Little Helper'),
        (54499, 1, 54524, 'The Abominable Greench - Wicked Little Helper');

        -- His fight is scripted in ScriptDev3 (boss_abominable_greench): Shrink
        -- Heart, Cleave, the throws, and Abominable Crush on each tree. A
        -- Strange Snowman (54523) casts Snow Crash where it lands. The two
        -- throw triggers act on the helper in their seat and Abominable
        -- Crush kills the tree (101886); their `spell_script_target` rows
        -- named gameobject 176210, a Command Tent.
        DELETE FROM `script_binding` WHERE `ScriptName` IN ('boss_abominable_greench', 'npc_greench_strange_snowman');
        INSERT INTO `script_binding` (`type`, `ScriptName`, `bind`, `data`) VALUES
        (0, 'boss_abominable_greench', 54499, 0),
        (0, 'npc_greench_strange_snowman', 54523, 0);

        DELETE FROM `spell_script_target` WHERE `entry` IN (101886, 101942, 101945);
        INSERT INTO `spell_script_target` (`entry`, `type`, `targetEntry`, `inverseEffectMask`) VALUES
        (101886, 1, 54519, 0),      -- Abominable Crush: the Winter Veil Tree
        (101942, 1, 54509, 0),      -- Throw Strange Snowman Trigger: the Nasty Little Helper
        (101945, 1, 54524, 0);      -- Throw Winter Veil Tree Trigger: the Wicked Little Helper

        -- The yetis leave the area while the Greench holds the cave: every
        -- Mountain Yeti (2250) and Giant Yeti (2251), and the Skhowl (2452)
        -- spawn that stands in the cave. 176441 is the one Skhowl outside
        -- pool 308; the pooled ones are left alone.
        DELETE FROM `game_event_creature` WHERE `guid` IN (175832, 175834, 175838, 176056, 176057, 176154, 176155, 176158, 176162,
            176225, 176228, 176230, 176274, 176277, 176390, 176418, 176419, 175833, 175835, 175836, 175837, 175839, 175840, 176051,
            176052, 176053, 176054, 176055, 176058, 176156, 176157, 176159, 176160, 176161, 176224, 176226, 176227, 176229, 176231,
            176232, 176272, 176273, 176275, 176276, 176441);
        INSERT INTO `game_event_creature` (`guid`, `event`) VALUES
        (175832, -2), (175834, -2), (175838, -2), (176056, -2), (176057, -2), (176154, -2), (176155, -2), (176158, -2), (176162, -2),
        (176225, -2), (176228, -2), (176230, -2), (176274, -2), (176277, -2), (176390, -2), (176418, -2), (176419, -2),
        (175833, -2), (175835, -2), (175836, -2), (175837, -2), (175839, -2), (175840, -2), (176051, -2), (176052, -2),
        (176053, -2), (176054, -2), (176055, -2), (176058, -2), (176156, -2), (176157, -2), (176159, -2), (176160, -2),
        (176161, -2), (176224, -2), (176226, -2), (176227, -2), (176229, -2), (176231, -2), (176232, -2), (176272, -2),
        (176273, -2), (176275, -2), (176276, -2),
        (176441, -2);

        -- Stolen Treats: the helpers drop them when the Greench dies, and
        -- until he respawns five minutes later everyone on the quest can
        -- take some ("4-5 characters done per kill", Warcraft Wiki). The
        -- sacks are not consumable, so they stay after each use, and they
        -- cannot be used (flag 0x10, no interact) until the Greench's death
        -- script opens them. With animprogress above 0 a use also resets
        -- an object's flags to its template, which would lock the sack
        -- again after the first player.
        UPDATE `gameobject_template` SET `flags` = 20 WHERE `entry` IN (209497, 209506);   -- GO_FLAG_INTERACT_COND | GO_FLAG_NO_INTERACT
        UPDATE `gameobject` SET `animprogress` = 0 WHERE `guid` IN (204764, 204765, 204766, 204767, 204768, 204769);

        -- The Rotten Little Helpers guarding Metzen yell, run and vanish
        -- when the Greench dies. They come back with him.
        DELETE FROM `db_script_string` WHERE `entry` IN (2000005310, 2000005311);
        INSERT INTO `db_script_string` (`entry`, `content_default`, `sound`, `type`, `language`, `emote`, `comment`) VALUES
        (2000005310, 'They''ve killed the Greench!', 0, 1, 0, 0, 'Rotten Little Helper - yell when the Greench dies'),
        (2000005311, 'Run!', 0, 1, 0, 0, 'Rotten Little Helper - yell when the Greench dies');

        -- Metzen (354570) waits in the pen. When the Greench dies he walks to
        -- the rescue spot (44.0, 39.7) and gives credit to everyone within
        -- 100 yards (102760 Rescue Metzen Credit); latecomers get it from his
        -- gossip. He goes back to the pen when the Greench respawns.
        UPDATE `creature` SET `spawntimesecs` = 5 WHERE `guid` = 354570;

        DELETE FROM `creature_linking` WHERE `guid` IN (354287, 354288, 354570);
        INSERT INTO `creature_linking` (`guid`, `master_guid`, `flag`) VALUES
        (354287, 354284, 1152),     -- FLAG_RESPAWN_ON_RESPAWN | FLAG_CANT_SPAWN_IF_BOSS_DEAD
        (354288, 354284, 1152),
        (354570, 354284, 256);      -- FLAG_DESPAWN_ON_RESPAWN

        -- The Greench's death script. Source is the Greench, target the
        -- player who killed him; data_flags 0x10 picks the buddy by guid.
        DELETE FROM `db_scripts` WHERE `script_type` = 4 AND `id` = 54499;
        INSERT INTO `db_scripts` (`script_type`, `id`, `delay`, `command`, `datalong`, `datalong2`, `buddy_entry`, `search_radius`, `data_flags`, `dataint`, `x`, `y`, `z`, `o`, `comments`) VALUES
        (4, 54499, 2, 0, 0, 0, 55003, 354287, 16, 2000005310, 0, 0, 0, 0, 'Rotten Little Helper 354287 - yell'),
        (4, 54499, 2, 27, 8, 0, 209497, 204767, 16, 0, 0, 0, 0, 0, 'Stolen Treats 204767 - allow use'),
        (4, 54499, 2, 27, 8, 0, 209497, 204768, 16, 0, 0, 0, 0, 0, 'Stolen Treats 204768 - allow use'),
        (4, 54499, 2, 27, 8, 0, 209497, 204769, 16, 0, 0, 0, 0, 0, 'Stolen Treats 204769 - allow use'),
        (4, 54499, 2, 27, 8, 0, 209506, 204764, 16, 0, 0, 0, 0, 0, 'Stolen Treats 204764 - allow use'),
        (4, 54499, 2, 27, 8, 0, 209506, 204765, 16, 0, 0, 0, 0, 0, 'Stolen Treats 204765 - allow use'),
        (4, 54499, 2, 27, 8, 0, 209506, 204766, 16, 0, 0, 0, 0, 0, 'Stolen Treats 204766 - allow use'),
        (4, 54499, 3, 0, 0, 0, 55003, 354288, 16, 2000005311, 0, 0, 0, 0, 'Rotten Little Helper 354288 - yell'),
        (4, 54499, 4, 25, 1, 0, 55003, 354287, 16, 0, 0, 0, 0, 0, 'Rotten Little Helper 354287 - run'),
        (4, 54499, 4, 25, 1, 0, 55003, 354288, 16, 0, 0, 0, 0, 0, 'Rotten Little Helper 354288 - run'),
        (4, 54499, 4, 3, 0, 0, 55003, 354287, 16, 0, 194.046, -197.864, 144.276, 0, 'Rotten Little Helper 354287 - flee'),
        (4, 54499, 4, 3, 0, 0, 55003, 354288, 16, 0, 114.317, -347.169, 149.911, 0, 'Rotten Little Helper 354288 - flee'),
        (4, 54499, 4, 18, 8000, 0, 55003, 354287, 20, 0, 0, 0, 0, 0, 'Rotten Little Helper 354287 - despawn in 8 s'),
        (4, 54499, 4, 18, 8000, 0, 55003, 354288, 20, 0, 0, 0, 0, 0, 'Rotten Little Helper 354288 - despawn in 8 s'),
        (4, 54499, 5, 3, 0, 0, 15664, 354570, 16, 0, 193.675, -287.519, 151.944, 3.21022, 'Metzen the Reindeer - walk to the rescue spot'),
        (4, 54499, 9, 15, 102760, 0, 15664, 354570, 28, 0, 0, 0, 0, 0, 'Metzen the Reindeer - cast Rescue Metzen Credit'),
        (4, 54499, 300, 27, 4, 0, 209497, 204767, 16, 0, 0, 0, 0, 0, 'Stolen Treats 204767 - lock again as the Greench respawns'),
        (4, 54499, 300, 27, 4, 0, 209497, 204768, 16, 0, 0, 0, 0, 0, 'Stolen Treats 204768 - lock again as the Greench respawns'),
        (4, 54499, 300, 27, 4, 0, 209497, 204769, 16, 0, 0, 0, 0, 0, 'Stolen Treats 204769 - lock again as the Greench respawns'),
        (4, 54499, 300, 27, 4, 0, 209506, 204764, 16, 0, 0, 0, 0, 0, 'Stolen Treats 204764 - lock again as the Greench respawns'),
        (4, 54499, 300, 27, 4, 0, 209506, 204765, 16, 0, 0, 0, 0, 0, 'Stolen Treats 204765 - lock again as the Greench respawns'),
        (4, 54499, 300, 27, 4, 0, 209506, 204766, 16, 0, 0, 0, 0, 0, 'Stolen Treats 204766 - lock again as the Greench respawns');

        -- Metzen's gossip: the 4.3 option replaces the old reindeer dust one
        -- (item 21211 no longer drops). It shows while You're a Mean One...
        -- is in progress and the Greench is dead, and makes Metzen cast the
        -- credit spell.
        DELETE FROM `conditions` WHERE `condition_entry` BETWEEN 57950 AND 57955;
        INSERT INTO `conditions` (`condition_entry`, `type`, `value1`, `value2`, `comments`) VALUES
        (57950, 9, 6983, 1, 'You''re a Mean One... (6983, Horde) in progress'),
        (57951, 9, 7043, 1, 'You''re a Mean One... (7043, Alliance) in progress'),
        (57952, -2, 57950, 57951, 'You''re a Mean One... in progress, either faction'),
        (57953, 37, 54499, 100, 'The Abominable Greench alive within 100 yards'),
        (57954, -3, 57953, 0, 'The Abominable Greench not alive within 100 yards'),
        (57955, -1, 57952, 57954, 'You''re a Mean One... in progress and the Greench is dead');

        UPDATE `gossip_menu_option` SET `option_text` = 'You''re free, Metzen. The bad greench can''t hurt you anymore.', `condition_id` = 57955
            WHERE `menu_id` = 6763 AND `id` = 0;
        UPDATE `npc_text` SET `text0_0` = 'Metzen''s eyes light up with reindeer joy.' WHERE `ID` = 8077;

        DELETE FROM `db_scripts` WHERE `script_type` = 2 AND `id` = 6763;
        INSERT INTO `db_scripts` (`script_type`, `id`, `delay`, `command`, `datalong`, `datalong2`, `buddy_entry`, `search_radius`, `data_flags`, `dataint`, `x`, `y`, `z`, `o`, `comments`) VALUES
        (2, 6763, 0, 15, 102760, 0, 0, 0, 12, 0, 0, 0, 0, 0, 'Metzen the Reindeer - cast Rescue Metzen Credit');

        -- You're a Mean One... (6983 Horde, 7043 Alliance): the 4.3 daily
        -- group quest. Level 80, no prerequisite, rewards a Stolen Present
        -- and 8g 27s at level 85. The Horde text says "Ogrimmar" on live.
        UPDATE `quest_template` SET `MinLevel` = 80, `PrevQuestId` = 0, `RewItemId1` = 73792, `RewItemCount1` = 1, `RewMoneyMaxLevel` = 82700,
            `ObjectiveText1` = 'Free Metzen the Reindeer',
            `Objectives` = 'Recover the Stolen Treats and free Metzen the Reindeer after defeating the Abominable Greench, who is hiding out near Growless Cave in the Hillsbrad Foothills.'
            WHERE `entry` IN (6983, 7043);
        UPDATE `quest_template` SET `Details` = 'A creature called "The Abominable Greench" stole our shipment of treats, $N.  Be careful though!  He''s vicious and a bunch of those little green gnomes do his bidding!$B$BYou''re gonna need some help in facing him.  Rumor has it he''s holding our treats and our beloved Metzen the Reindeer at Growless Cave in the Hillsbrad Foothills!  Find the treats $N and bring them back before the celebration is ruined and all the children of Ogrimmar are disappointed!'
            WHERE `entry` = 6983;
        UPDATE `quest_template` SET `Details` = 'A creature called "The Abominable Greench" stole our shipment of treats, $N.  Be careful though!  He''s vicious and a bunch of those little green gnomes do his bidding!$B$BYou''re gonna need some help in facing him.  Rumor has it he''s holding our treats and our beloved Metzen the Reindeer at Growless Cave in the Hillsbrad Foothills!  Find the treats $N and bring them back before the celebration is ruined and all the children of Stormwind are disappointed!'
            WHERE `entry` = 7043;

        -- ----------------------------------------------------------------
        -- Removed quests and wrong quest givers
        -- ----------------------------------------------------------------

        -- Gone in 4.3: Stolen Winter Veil Treats (6963, 7042), Metzen the
        -- Reindeer (8746, 8762) and The Hero of the Day (8763, 8799).
        DELETE FROM `disables` WHERE `sourceType` = 1 AND `entry` IN (6963, 7042, 8746, 8762, 8763, 8799);
        INSERT INTO `disables` (`sourceType`, `entry`, `flags`, `data`, `comment`) VALUES
        (1, 6963, 0, 0, 'Deprecated quest: Stolen Winter Veil Treats (Horde)'),
        (1, 7042, 0, 0, 'Deprecated quest: Stolen Winter Veil Treats (Alliance)'),
        (1, 8746, 0, 0, 'Deprecated quest: Metzen the Reindeer (Horde)'),
        (1, 8762, 0, 0, 'Deprecated quest: Metzen the Reindeer (Alliance)'),
        (1, 8763, 0, 0, 'Deprecated quest: The Hero of the Day (Alliance)'),
        (1, 8799, 0, 0, 'Deprecated quest: The Hero of the Day (Horde)');

        -- Quest givers as on the 4.3 Wowhead pages: Great-father Winter
        -- (13445) and Greatfather Winter (13444) only take the turn-ins of
        -- the quests that send players to them. The Reason for the Season
        -- starts at Furmund (9550) and Goli Krumn (1365) and ends at Sagorne
        -- Creststrider (13417) and Historian Karnik (2916), who then start
        -- The Feast of Winter Veil, not Baine (36648). Cairne (3057) and
        -- Magni (2784) are gone; Baine Bloodhoof (36648) and Muradin
        -- Bronzebeard (42928) already take those turn-ins. The Winter Veil
        -- Gift offers only this year's quest (28878), not 2009's (13966).
        DELETE FROM `quest_relations` WHERE `role` = 0 AND (`entry`, `quest`) IN (
            (13445, 6961), (13445, 7024), (13445, 8828), (13445, 6984),
            (13444, 7022), (13444, 7023), (13444, 7045),
            (13417, 6964), (2916, 7062), (36648, 7061),
            (187236, 13966));
        DELETE FROM `quest_relations` WHERE `role` = 1 AND (`entry`, `quest`) IN ((3057, 7061), (2784, 7063));

        -- -- PLACE UPDATE SQL ABOVE -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
        -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -

        -- If we get here ok, commit the changes
        IF bRollback = TRUE THEN
            ROLLBACK;
            SHOW ERRORS;
            SELECT '* UPDATE FAILED *' AS `===== Status =====`,@cCurResult AS `===== DB is on Version: =====`;
        ELSE
            -- Keep the change and its version marker atomic.
            INSERT INTO `db_version` VALUES (@cNewVersion, @cNewStructure, @cNewContent, @cNewDescription, @cNewComment);
            IF bRollback = TRUE THEN
                ROLLBACK;
                SHOW ERRORS;
                SELECT '* UPDATE FAILED *' AS `===== Status =====`,@cCurResult AS `===== DB is on Version: =====`;
            ELSE
                COMMIT;
                SET @cNewResult := (SELECT `description` FROM `db_version` WHERE `version`=@cNewVersion AND `structure`=@cNewStructure AND `content`=@cNewContent);
                SELECT '* UPDATE COMPLETE *' AS `===== Status =====`,@cNewResult AS `===== DB is now on Version =====`;
            END IF;
        END IF;
    ELSE    -- Current version is not the expected version
        IF (@cCurVersion = @cNewVersion
            AND @cCurStructure = @cNewStructure
            AND @cCurContent = @cNewContent
            AND @cCurResult = @cNewResult
            AND @cNewResult = @cNewDescription) THEN    -- Does the current version match the new version
            SELECT '* UPDATE SKIPPED *' AS `===== Status =====`,@cCurResult AS `===== DB is already on Version =====`;
        ELSE    -- Current version is not one related to this update
            IF(@cCurResult IS NULL) THEN    -- Something has gone wrong
                SELECT '* UPDATE FAILED *' AS `===== Status =====`,'Unable to locate DB Version Information' AS `============= Error Message =============`;
            ELSE
                IF(@cOldResult IS NULL) THEN    -- Something has gone wrong
                    SET @cCurVersion := (SELECT `version` FROM `db_version` ORDER BY `version` DESC, `STRUCTURE` DESC, `CONTENT` DESC LIMIT 0,1);
                    SET @cCurStructure := (SELECT `STRUCTURE` FROM `db_version` ORDER BY `version` DESC, `STRUCTURE` DESC, `CONTENT` DESC LIMIT 0,1);
                    SET @cCurContent := (SELECT `Content` FROM `db_version` ORDER BY `version` DESC, `STRUCTURE` DESC, `CONTENT` DESC LIMIT 0,1);
                    SET @cCurOutput = CONCAT(@cCurVersion, '_', @cCurStructure, '_', @cCurContent, ' - ',@cCurResult);
                    SET @cOldResult = CONCAT('Rel',@cOldVersion, '_', @cOldStructure, '_', @cOldContent, ' - ','IS NOT APPLIED');
                    SELECT '* UPDATE SKIPPED *' AS `===== Status =====`,@cOldResult AS `=== Expected ===`,@cCurOutput AS `===== Found Version =====`;
                ELSE
                    SET @cCurVersion := (SELECT `version` FROM `db_version` ORDER BY `version` DESC, `STRUCTURE` DESC, `CONTENT` DESC LIMIT 0,1);
                    SET @cCurStructure := (SELECT `STRUCTURE` FROM `db_version` ORDER BY `version` DESC, `STRUCTURE` DESC, `CONTENT` DESC LIMIT 0,1);
                    SET @cCurContent := (SELECT `Content` FROM `db_version` ORDER BY `version` DESC, `STRUCTURE` DESC, `CONTENT` DESC LIMIT 0,1);
                    SET @cCurOutput = CONCAT(@cCurVersion, '_', @cCurStructure, '_', @cCurContent, ' - ',@cCurResult);
                    SELECT '* UPDATE SKIPPED *' AS `===== Status =====`,@cOldResult AS `=== Expected ===`,@cCurOutput AS `===== Found Version =====`;
                END IF;
            END IF;
        END IF;
    END IF;
END $$

DELIMITER ;

-- Execute the procedure
CALL update_mangos();

-- Drop the procedure
DROP PROCEDURE IF EXISTS `update_mangos`;

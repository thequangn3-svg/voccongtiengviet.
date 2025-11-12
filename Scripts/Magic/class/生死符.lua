-- 灵犀咒
local tbTable = GameMain:GetMod("MagicHelper");
local tbMagic = tbTable:GetMagic("生死符");


function tbMagic:Init()
end

function tbMagic:TargetCheck(k, t)
	local tLuaHelper = t.LuaHelper
	if (t:CheckSpecialFlag(g_emNpcSpecailFlag.FALG_LINGXIZHOU) > 0) then
		self:SetCheckMsg(XT("该角色已被释放过心印诀，无法再次使用"))
		return false
	end
	if (t.Camp == g_emFightCamp.Player) then
		self:SetCheckMsg(XT("不能对己方角色使用"))
		return false
	end
	if (not t.IsAlive) then
		self:SetCheckMsg(XT("该角色已经失去灵智"))
		return false
	end
	if (tLuaHelper:IsDisciple() and not t:CheckHealthState(g_emNpcHealthState.Coma)) then
		self:SetCheckMsg(XT("该角色未处于昏迷状态"))
		return false
	end
	
	return true;
end

function tbMagic:MagicEnter(IDs, IsThing)
	self.TargetID = IDs[0]
	self.target = ThingMgr:FindThingByID(self.TargetID)
	self.tLuaHelper = self.target.LuaHelper
	self.IsDisciple = self.tLuaHelper:IsDisciple()
end

function tbMagic:MagicStep(dt, duration)--返回值  0继续 1成功并结束 -1失败并结束		
	if (self.IsDisciple and not self.target:CheckHealthState(g_emNpcHealthState.Coma)) then
		return -1 -- 内门需要昏迷
	end

	self:SetProgress(duration/self.magic.Param1);
	if duration >= self.magic.Param1 then	
		return 1;	
	end
	return 0;
end

function tbMagic:MagicLeave(success)
	if success == true then
		local magicres = false
		if (self.IsDisciple) then
			local tLuaHelper = self.target.LuaHelper
			local LuaHelper = self.bind.LuaHelper;

			local tGLevel = tLuaHelper:GetGLevel()
			local tPerception = tLuaHelper:GetPerception()
			local GLevel = LuaHelper:GetGLevel()
			local Perception = LuaHelper:GetPerception()
			local daohang = LuaHelper:GetDaoHang();
			
			local rate = (GLevel - tGLevel) * 0.3 + (Perception - tPerception) * 0.1 + daohang * 0.01
			magicres = world:CheckRate(rate)
--[[
			print("tGLevel is", tGLevel)
			print("tPerception is", tPerception)
			print("GLevel is", GLevel)
			print("Perception is", Perception)
			print("daohang is", daohang)
			print("Rate is",  rate)
			print("result is", magicres)
			magicres = true
--]]--
			self.target:SetSpecialFlag(g_emNpcSpecailFlag.FALG_LINGXIZHOU, 1)
		else
			magicres = true
		end

		if magicres then					
			self.tLuaHelper:SetCamp(g_emFightCamp.Player, false)
			self.tLuaHelper:AddGongBySense()
		end
	end

	self.TargetID = nil
	self.target = nil
	self.IsDisciple = nil
	self.tLuaHelper = nil
end

function tbMagic:OnGetSaveData()
	return {IsDisciple = self.IsDisciple};	
end

function tbMagic:OnLoadData(tbData,IDs, IsThing)	
	self.TargetID = IDs[0]
	self.target = CS.XiaWorld.ThingMgr.Instance:FindThingByID(self.TargetID)
	self.tLuaHelper = self.target.LuaHelper
	self.IsDisciple = tbData.IsDisciple
end

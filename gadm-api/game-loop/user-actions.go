package gameloop

import "gadm-api/logger"

// BuildCityEv
type BuildCityEv struct {
	userId string
	admId  string
}

func (bc *BuildCityEv) Handle() {
	logger.Info("handle build city", "userId", bc.userId, "admId", bc.admId)
}

func newBuildCityEv(userId string, admId string) *BuildCityEv {
	return &BuildCityEv{
		userId: userId,
		admId:  admId,
	}
}

// AttackEv
type AttackEv struct {
	userId      string
	targetAdmId string
	sourceAdmId string
}

func (ae *AttackEv) Handle() {
	logger.Info("handle attack", "userId", ae.userId, "targetAdmId", ae.targetAdmId, "sourceAdmId", ae.sourceAdmId)
}

func newAttackEv(userId string, targetAdmId string, sourceAdmId string) *AttackEv {
	return &AttackEv{
		userId:      userId,
		targetAdmId: targetAdmId,
		sourceAdmId: sourceAdmId,
	}
}

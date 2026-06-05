package gameloop

type EvHandler interface {
	Handle()
}

type Node struct {
	evHandler EvHandler
	next      *Node
	prev      *Node
}

func NewNode(evHandler EvHandler) *Node {
	return &Node{
		evHandler: evHandler,
	}
}

func (n *Node) SetNext(next *Node) {
	n.next = next
}

func (n *Node) SetPrev(prev *Node) {
	n.prev = prev
}

func newAttackEvNode(userId string, targetAdmId string, sourceAdmId string) *Node {
	return NewNode(newAttackEv(userId, targetAdmId, sourceAdmId))
}

func newBuildCityEvNode(userId string, admId string) *Node {
	return NewNode(newBuildCityEv(userId, admId))
}

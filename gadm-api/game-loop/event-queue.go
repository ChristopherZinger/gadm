package gameloop

import "iter"

type EventsQueue struct {
	root   *Node
	tail   *Node
	length int
}

func NewEventsQueue(root *Node) *EventsQueue {
	return &EventsQueue{
		root:   root,
		tail:   nil,
		length: 0,
	}
}

func (eq *EventsQueue) PopEvQueue() *EventsQueue {
	root := eq.root
	eq.root = nil
	eq.tail = nil
	eq.length = 0

	return NewEventsQueue(root)
}

func (eq *EventsQueue) getRoot() *Node {
	return eq.root
}

func (eq *EventsQueue) getTail() *Node {
	return eq.tail
}

func (eq *EventsQueue) appendEvent(event *Node) {
	if eq.root == nil {
		if eq.tail != nil {
			panic("root is nil but tail is not")
		}
		eq.root = event
		eq.tail = event
		eq.length = 1
	} else {
		eq.tail.SetNext(event)
		event.SetPrev(eq.tail)
		eq.tail = event
		eq.length++
	}
}

func (eq *EventsQueue) pop() *Node {
	if eq.tail == nil {
		return nil
	}
	tail := eq.tail
	if eq.tail == eq.root {
		eq.root = nil
		eq.tail = nil
		eq.length = 0
		return tail
	}
	eq.tail = tail.prev
	eq.tail.SetNext(nil)
	eq.length--

	return tail
}

func (eq *EventsQueue) unshift() *Node {
	if eq.root == nil {
		return nil
	}
	root := eq.root
	if eq.root == eq.tail {
		eq.root = nil
		eq.tail = nil
		eq.length = 0
		return root
	}
	eq.root = eq.root.next
	eq.root.SetPrev(nil)
	eq.length--
	return root
}

func (eq *EventsQueue) All() iter.Seq[*Node] {
	return func(yield func(*Node) bool) {
		ev := eq.getRoot()
		if ev == nil {
			return
		}

		for {
			if ev == nil {
				return
			}
			if !yield(ev) {
				return
			}
			ev = ev.next
		}
	}
}

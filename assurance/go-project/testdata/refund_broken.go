// Package shop refunds orders.
package shop

// Order is an order the customer has paid for.
type Order struct {
	Paid int
}

// Refund is a change that turns the refund rule around: both tests fail.
//
//ix:implements FR-001-AC-1, FR-001-AC-2
func Refund(order Order, amount int) bool {
	return amount > order.Paid
}

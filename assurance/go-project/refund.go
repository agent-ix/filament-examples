// Package shop refunds orders.
package shop

// Order is an order the customer has paid for.
type Order struct {
	Paid int
}

// Refund accepts a refund of at most the amount paid for the order.
//
//ix:implements FR-001-AC-1, FR-001-AC-2
func Refund(order Order, amount int) bool {
	return amount <= order.Paid
}

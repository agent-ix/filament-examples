package shop

import (
	"testing"

	ixtrace "github.com/agent-ix/ix-trace-go"
)

func TestRefundUpToAmountPaidIsAccepted(t *testing.T) {
	ixtrace.Verifies(t, "FR-001-AC-1")
	for _, amount := range []int{499, 500} {
		if !Refund(Order{Paid: 500}, amount) {
			t.Errorf("a refund of %d against 500 paid was refused", amount)
		}
	}
}

func TestRefundAboveAmountPaidIsRefused(t *testing.T) {
	ixtrace.Verifies(t, "FR-001-AC-2")
	if Refund(Order{Paid: 500}, 501) {
		t.Error("a refund above the amount paid was accepted")
	}
}

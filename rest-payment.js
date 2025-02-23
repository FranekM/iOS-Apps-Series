const stripe = require('stripe')('YOUR_STRIPE_SECRET_KEY');
// This example sets up an endpoint using the Express framework.
// Watch this video to get started: https://youtu.be/rPR2aJ6XnAc.

function postPaymentMock(req, res) {
    console.log(`${new Date().toLocaleString()}: /payment-mock POST request from ${req.ip}`);
    res.status(200).send('OK');
}

async function postPaymentSheet(req, res) {
    console.log(`${new Date().toLocaleString()}: /payment-sheet POST request from ${req.ip}`);

    const paymentStripe = req.body;
    if (!paymentStripe) {
        console.error('Invalid payment:', paymentStripe);
        res.status(400).send('Invalid payment.');
        return;
    }

    console.log(paymentStripe)
    if (!paymentStripe.currency) {
        paymentStripe.currency = 'usd';
    }
    if (!paymentStripe.amount || paymentStripe.amount <= 0) {
        paymentStripe.amount = 1000;
    }

  // Use an existing Customer ID if this is a returning customer.
    const customer = await stripe.customers.create();
    const ephemeralKey = await stripe.ephemeralKeys.create(
        {customer: customer.id},
        {apiVersion: '2025-01-27.acacia'}
    );
    const paymentIntent = await stripe.paymentIntents.create({
        amount: paymentStripe.amount,
        currency: paymentStripe.currency,
        customer: customer.id,
        // In the latest version of the API, specifying the `automatic_payment_methods` parameter
        // is optional because Stripe enables its functionality by default.
        automatic_payment_methods: {
            enabled: true,
        },
    });

    res.json({
        paymentIntent: paymentIntent.client_secret,
        ephemeralKey: ephemeralKey.secret,
        customer: customer.id,
        publishableKey: 'pk_test_51QuyJjInn5TOEhkgrbA8lVgsGQCbK7UeANsY23nuSh06nnuPiPk3dAwstShchTU0Jfy5xiefbWRd0awAknVVew7I00qxJiiJbs'
    });
}

module.exports = {
    postPaymentMock,
    postPaymentSheet
};

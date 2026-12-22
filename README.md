# kilohinta.el

Compare grocery offers by price per kilo (kilohinta, EUR/kg) in Emacs. Pack sizes differ (450 g vs 500 g coffee bags are the classic Finnish example), so the shelf price alone does not tell you which offer is cheaper.

- `M-x kilohinta-calculate` - prompt for shelf price and pack weight (Finnish decimal commas, `g`/`kg` accepted), insert e.g. `12,20 €/kg`.
- `M-x kilohinta-compare-region` - rank selected lines `Name; price; weight` cheapest EUR/kg first:

  ```
  Coffee A; 6,00; 500 g
  Coffee B; 5,49; 450 g
  Coffee C; 11,00; 1 kg
  ```

  ranks Coffee C (11,00 €/kg) before Coffee A (12,00 €/kg) and Coffee B (12,20 €/kg).

Live calculator: [Kahvi Tarjous kilohintalaskuri](https://kahvitarjous.com/kahvin-kilohinta/)

Maintainer: Kahvi Tarjous <support@kahvitarjous.com>. MIT license.

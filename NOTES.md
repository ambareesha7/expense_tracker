## Notes
### Handling currency
- I used the `Decimal` library to handle currency. so that we can perform precise arithmetic operations on monetary values.
- we can extend the functionality of the `ex_money` library to support additional currency formats and symbols.
- I spent a lot of time on money handling resources and documentation. then decided to use the `Decimal` library for currency handling.
- I added a validation with proper error messages to check added amount is positive number(integer or float) on LiveView(UI) so user can't add any invalid amount.

### UI
- I showed required fields on the form so user can be easily informed about spending limits
- I used new version of Phoenix 1.8, Tailwind CSS, and DaisyUI for styling.

### Testing
- I added most of the tests to cover all the functionality of the application.

### Notes
- I added most of the validation and error handling. on LiveView(UI) then I realised that the schema level validations are also important to ensure data integrity and consistency. however, I tried to implement embedded schema and validations, then use input_for/1 in LiveView to handle form submissions but there was a bug then left it as it is.


### To start your Phoenix server:

* Run `mix setup` to install and setup dependencies
* Start Phoenix endpoint with `mix phx.server` or inside IEx with `iex -S mix phx.server`

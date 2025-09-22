import * as dotenv from "dotenv";
dotenv.config();

import { app } from "./server"

const port = process.env.PORT || 3005;

app.listen(port, () => {
  console.log(`Example app listening on port ${port}`)
})

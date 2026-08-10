const jwt = require("jsonwebtoken");
const { UnauthorizedError } = require("../utils/AppError");

function authMiddleware(req, res, next) {
  const authHeader = req.headers.authorization || "";
  const [scheme, token] = authHeader.split(" ");

  if (scheme !== "Bearer" || !token) {
    return next(new UnauthorizedError("Missing or malformed Authorization header"));
  }

  try {
    const payload = jwt.verify(token, process.env.JWT_SECRET);
    // payload: { userId, role, branchId, iat, exp }
    req.user = payload;
    next();
  } catch (err) {
    if (err.name === "TokenExpiredError") {
      return next(new UnauthorizedError("Session expired, please log in again"));
    }
    return next(new UnauthorizedError("Invalid token"));
  }
}

module.exports = authMiddleware;

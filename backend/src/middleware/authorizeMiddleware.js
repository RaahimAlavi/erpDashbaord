const { ForbiddenError } = require("../utils/AppError");

/**
 * Restricts a route to specific roles, e.g. authorize("admin").
 * Row-level scoping (branch/user ownership) is handled separately inside
 * each repository query, NOT here - this middleware only gates whole
 * endpoints (e.g. an admin-only "manage users" route).
 */
function authorize(...allowedRoles) {
  return (req, res, next) => {
    if (!req.user || !allowedRoles.includes(req.user.role)) {
      return next(new ForbiddenError("You do not have permission to perform this action"));
    }
    next();
  };
}

module.exports = authorize;

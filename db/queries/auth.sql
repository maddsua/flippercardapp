-- name: InsertSession :one
insert into user_sessions (
	id,
	created_at,
	expires_at,
	user_id,
	secret
) values (
	sqlc.arg(id),
	sqlc.arg(created_at),
	sqlc.arg(expires_at),
	sqlc.arg(user_id),
	sqlc.arg(secret)
) returning *;

-- name: GetSession :one
select * from user_sessions
where id = sqlc.arg(id);

-- name: InvalidateSession :exec
update user_sessions
set expires_at = 0, secret = null
where id = sqlc.arg(id);

-- name: SetSessionExpirationTime :one
update user_sessions
set expires_at = sqlc.arg(expires_at)
where id = sqlc.arg(id)
returning *;

-- name: InsertUser :one
insert into users (
	id,
	created_at,
	name,
	password_hash,
	permissions
) values (
	sqlc.arg(id),
	sqlc.arg(created_at),
	sqlc.arg(name),
	sqlc.arg(password_hash),
	sqlc.arg(permissions)
) returning *;

-- name: GetUserByID :one
select * from users
where id = sqlc.arg(id);

-- name: GetUserByName :one
select * from users
where name = sqlc.arg(name);

-- name: SetUserPassword :one
update users
	set password_hash = sqlc.arg(password_hash)
where id = sqlc.arg(id)
returning *;

-- name: SetUserPermissions :one
update users
	set permissions = sqlc.arg(permissions)
where id = sqlc.arg(id)
returning *;

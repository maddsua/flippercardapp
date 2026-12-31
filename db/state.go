package db

import (
	"context"
	"database/sql"
	"fmt"
	"log/slog"
	"time"

	"github.com/google/uuid"
	db_gen "github.com/maddsua/flippercardapp/db/generated"
	"github.com/maddsua/flippercardapp/db/model"
	"github.com/maddsua/flippercardapp/db/types"
	"github.com/maddsua/flippercardapp/utils"
	"golang.org/x/crypto/bcrypt"
)

type RootUserInitParams struct {
	Username      string
	Password      string
	PasswordReset bool
}

func RootUserInit(db *sql.DB, params RootUserInitParams) error {

	// skip user init if it's not set, obviously
	if params.Username == "" {
		return nil
	}

	ctx, cancel := context.WithTimeout(context.Background(), 15*time.Second)
	defer cancel()

	tx, err := NewWrapper(db).BeginTx(ctx)
	if err != nil {
		return fmt.Errorf("sqlc.BeginTx: %v", err)
	}

	defer tx.Rollback()

	if err := createOrResetRootUser(ctx, tx, &params); err != nil {
		return err
	}

	if err := tx.Commit(); err != nil {
		return fmt.Errorf("sqlc.Commit: %v", err)
	}

	return nil
}

func createOrResetRootUser(ctx context.Context, tx *TxWrapper, params *RootUserInitParams) error {

	password, displayPassword := params.Password, "***"
	if password == "" {
		password = utils.NewRandomBcryptPassword(64)
		displayPassword = password
	}

	hashedPassword, err := bcrypt.GenerateFromPassword([]byte(password), bcrypt.DefaultCost)
	if err != nil {
		return fmt.Errorf("bcrypt.GenerateFromPassword: %v", err)
	}

	user, err := tx.GetUserByName(ctx, params.Username)
	if IsNull(err) {
		return createRootUserEntry(ctx, tx, params.Username, hashedPassword, displayPassword)
	} else if err != nil {
		return fmt.Errorf("sqlc.GetUserByName: %v", err)
	}

	if params.PasswordReset {
		if err := resetRootUserPassword(ctx, tx, user.ID, hashedPassword, displayPassword); err != nil {
			return err
		}
	}

	if !user.Permissions.Permissions.Admin {
		if err := resetRootUserPermissions(ctx, tx, user.ID); err != nil {
			return err
		}
	}

	return nil
}

func createRootUserEntry(ctx context.Context, tx *TxWrapper, username string, hashedPassword []byte, displayPassword string) error {

	user, err := tx.InsertUser(ctx, db_gen.InsertUserParams{
		ID:           uuid.New(),
		CreatedAt:    types.NewTime(time.Now()),
		Name:         username,
		PasswordHash: hashedPassword,
		Permissions: model.NullUserPermissions{
			Permissions: model.UserPermissions{
				Admin: true,
			},
			Valid: true,
		},
	})

	if err != nil {
		return fmt.Errorf("sqlc.InsertUser: %v", err)
	}

	slog.Warn("Add a root user",
		slog.String("id", user.ID.String()),
		slog.String("username", user.Name),
		slog.String("password", displayPassword))

	return nil
}

func resetRootUserPassword(ctx context.Context, tx *TxWrapper, userID uuid.UUID, hashedPassword []byte, displayPassword string) error {

	user, err := tx.SetUserPassword(ctx, db_gen.SetUserPasswordParams{
		ID:           userID,
		PasswordHash: hashedPassword,
	})

	if err != nil {
		return fmt.Errorf("sqlc.SetUserPassword: %v", err)
	}

	slog.Warn("Reset root user password",
		slog.String("id", user.ID.String()),
		slog.String("username", user.Name),
		slog.String("password", displayPassword))

	return nil
}

func resetRootUserPermissions(ctx context.Context, tx *TxWrapper, userID uuid.UUID) error {

	user, err := tx.SetUserPermissions(ctx, db_gen.SetUserPermissionsParams{
		ID: userID,
		Permissions: model.NullUserPermissions{
			Permissions: model.UserPermissions{
				Admin: true,
			},
			Valid: true,
		},
	})

	if err != nil {
		return fmt.Errorf("sqlc.SetUserPermissions: %v", err)
	}

	slog.Warn("Reset root user permissions",
		slog.String("id", user.ID.String()),
		slog.String("username", user.Name))

	return nil
}

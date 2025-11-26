'use strict';

module.exports = {
  up: async (queryInterface, Sequelize) => {
    await queryInterface.createTable('{{table_name}}', {
      id: {
        type: Sequelize.UUID,
        defaultValue: Sequelize.UUIDV4,
        primaryKey: true,
      },
      // Add your columns here
      // Example:
      // name: {
      //   type: Sequelize.STRING,
      //   allowNull: false,
      // },
      createdAt: {
        type: Sequelize.DATE,
        allowNull: false,
        defaultValue: Sequelize.NOW,
      },
      updatedAt: {
        type: Sequelize.DATE,
        allowNull: false,
        defaultValue: Sequelize.NOW,
      },
    });

    // Add indexes if needed
    // await queryInterface.addIndex('{{table_name}}', ['column_name']);
  },

  down: async (queryInterface, Sequelize) => {
    await queryInterface.dropTable('{{table_name}}');
  },
};


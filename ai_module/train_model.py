"""
AI-Based Plant Disease Detection System
CNN Training Script (TensorFlow / Keras)
======================================================
This script loads images from a dataset directory, performs data augmentation,
builds a 5-layer Convolutional Neural Network (CNN), trains the model,
evaluates validation accuracy, and exports the trained weights.
"""

import os
import json
import numpy as np

def build_cnn_model(img_height=128, img_width=128, num_classes=24):
    """
    Constructs a Convolutional Neural Network (CNN) architecture
    tailored for plant leaf disease feature extraction and classification.
    """
    try:
        import tensorflow as tf  # type: ignore
        from tensorflow.keras import layers, models  # type: ignore
    except ImportError:
        print("[ERROR] TensorFlow is not installed. Please run: pip install tensorflow")
        return None

    model = models.Sequential([
        # Layer 1: Input & First Convolutional Block
        layers.Input(shape=(img_height, img_width, 3)),
        layers.Rescaling(1./255),
        
        layers.Conv2D(32, (3, 3), activation='relu', padding='same'),
        layers.BatchNormalization(),
        layers.MaxPooling2D((2, 2)),

        # Layer 2: Second Convolutional Block
        layers.Conv2D(64, (3, 3), activation='relu', padding='same'),
        layers.BatchNormalization(),
        layers.MaxPooling2D((2, 2)),

        # Layer 3: Third Convolutional Block
        layers.Conv2D(128, (3, 3), activation='relu', padding='same'),
        layers.BatchNormalization(),
        layers.MaxPooling2D((2, 2)),

        # Layer 4: Fourth Convolutional Block for Deep Feature Maps
        layers.Conv2D(128, (3, 3), activation='relu', padding='same'),
        layers.BatchNormalization(),
        layers.MaxPooling2D((2, 2)),

        # Flatten & Fully-Connected Dense Classification Head
        layers.Flatten(),
        layers.Dense(256, activation='relu'),
        layers.Dropout(0.5), # Regularization to prevent overfitting
        layers.Dense(num_classes, activation='softmax')
    ])

    model.compile(
        optimizer='adam',
        loss='sparse_categorical_crossentropy',
        metrics=['accuracy']
    )

    return model

def train(data_dir="dataset", epochs=15, batch_size=32, save_path="plant_disease_model.keras"):
    """
    Loads dataset (supports single folder OR Kaggle Train/Validation split layout)
    and trains the CNN classifier.
    """
    import tensorflow as tf  # type: ignore

    train_split_dir = os.path.join(data_dir, "Train", "Train")
    val_split_dir = os.path.join(data_dir, "Validation", "Validation")
    if not os.path.isdir(train_split_dir):
        train_split_dir = os.path.join(data_dir, "Train")
        val_split_dir = os.path.join(data_dir, "Validation")

    if os.path.isdir(train_split_dir) and os.path.isdir(val_split_dir):
        print(f"[*] Detected Kaggle Train/Validation split dataset in '{data_dir}'...")
        train_ds = tf.keras.utils.image_dataset_from_directory(
            train_split_dir,
            image_size=(128, 128),
            batch_size=batch_size
        )
        val_ds = tf.keras.utils.image_dataset_from_directory(
            val_split_dir,
            image_size=(128, 128),
            batch_size=batch_size
        )
    elif os.path.exists(data_dir):
        print(f"[*] Loading training dataset from '{data_dir}'...")
        train_ds = tf.keras.utils.image_dataset_from_directory(
            data_dir,
            validation_split=0.2,
            subset="training",
            seed=123,
            image_size=(128, 128),
            batch_size=batch_size
        )
        val_ds = tf.keras.utils.image_dataset_from_directory(
            data_dir,
            validation_split=0.2,
            subset="validation",
            seed=123,
            image_size=(128, 128),
            batch_size=batch_size
        )
    else:
        print(f"[WARN] Dataset directory '{data_dir}' not found.")
        print("Place Kaggle Plant Disease Recognition Dataset (Train/Validation) or PlantVillage folders inside 'ai_module/dataset/'.")
        return

    class_names = train_ds.class_names
    num_classes = len(class_names)
    print(f"[+] Found {num_classes} classes: {class_names}")

    # Build and summarize model
    model = build_cnn_model(img_height=128, img_width=128, num_classes=num_classes)
    model.summary()

    # Train model
    print(f"[*] Beginning model training for {epochs} epochs...")
    history = model.fit(
        train_ds,
        validation_data=val_ds,
        epochs=epochs
    )

    # Save model
    model.save(save_path)
    print(f"[SUCCESS] Trained CNN model successfully saved to '{save_path}'!")

if __name__ == "__main__":
    train()

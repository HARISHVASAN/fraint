import React from 'react';
import { Modal as TamaguiModal, styled, ModalProps as TamaguiModalProps } from '@tamagui/core';
import { View } from 'react-native';
import { Card } from './Card';
import { Button } from './Button';

export interface ModalProps extends TamaguiModalProps {
  visible: boolean;
  onClose: () => void;
  title?: string;
  children: React.ReactNode;
  showCloseButton?: boolean;
  closeOnBackdropPress?: boolean;
}

const Overlay = styled(View, {
  position: 'absolute',
  top: 0,
  left: 0,
  right: 0,
  bottom: 0,
  backgroundColor: 'rgba(0, 0, 0, 0.5)',
  justifyContent: 'center',
  alignItems: 'center',
  zIndex: 1000,
});

const ModalContent = styled(Card, {
  width: '90%',
  maxWidth: 400,
  maxHeight: '80%',
  margin: '$md',
});

const ModalHeader = styled(View, {
  flexDirection: 'row',
  justifyContent: 'space-between',
  alignItems: 'center',
  marginBottom: '$md',
});

const ModalTitle = styled(TamaguiModal, {
  fontSize: '$lg',
  fontWeight: 'semibold',
  color: '$foreground',
  flex: 1,
});

const CloseButton = styled(Button, {
  variant: 'ghost',
  size: 'sm',
  paddingHorizontal: '$sm',
  paddingVertical: '$xs',
});

export const Modal: React.FC<ModalProps> = ({
  visible,
  onClose,
  title,
  children,
  showCloseButton = true,
  closeOnBackdropPress = true,
  ...props
}) => {
  if (!visible) return null;

  const handleBackdropPress = () => {
    if (closeOnBackdropPress) {
      onClose();
    }
  };

  return (
    <Overlay onTouchEnd={handleBackdropPress}>
      <ModalContent onTouchEnd={(e) => e.stopPropagation()}>
        {(title || showCloseButton) && (
          <ModalHeader>
            {title && <ModalTitle>{title}</ModalTitle>}
            {showCloseButton && (
              <CloseButton onPress={onClose}>
                ✕
              </CloseButton>
            )}
          </ModalHeader>
        )}
        {children}
      </ModalContent>
    </Overlay>
  );
};


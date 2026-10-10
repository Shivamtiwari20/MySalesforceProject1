import { LightningElement, api, wire } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import startCall from '@salesforce/apex/CallController.startCall';
import endCall from '@salesforce/apex/CallController.endCall';
import saveDisposition from '@salesforce/apex/CallController.saveDisposition';

const STATE = {
    IDLE: 'idle',
    IN_CALL: 'inCall',
    WRAP_UP: 'wrapUp'
};

const DISPOSITION_OPTION = [
    { label: 'Interested', value: 'Interested' },
    { label: 'Not Interested', value: 'Not Interested' },
    { label: 'Callback', value: 'Callback' },
    { label: 'Wrong Number', value: 'Wrong Number' },
    { label: 'Resolved', value: 'Resolved' }
]

export default class ClickToCall extends LightningElement {
    @api recordId;
    @api objectApiName;

    phoneNumber;
    callLogId;
    state = STATE.IDLE;
    isLoading = false;
    disposition;
    notes = '';
    dispositionOptions = DISPOSITION_OPTION;

    get phoneFields() {
        return [`${this.objectApiName}.Phone`];
    }

    @wire(getRecord, { recordId: '$recordId', fields: '$phoneFields' })
    wiredRecord({ data, error }) {
        if (data) {
            this.phoneNumber = getFieldValue(data, this.phoneFields[0]);
        } else if (error) {
            this.showToast({ title: 'Could not load phone number', message: this.errorMessage(error), variant: 'error' });
        }
    }

    get displayPhone() {
        return this.phoneNumber || 'No phone number on this record';
    }
    get isCallDisabled() {
        return !this.phoneNumber || this.isLoading;
    }

    get isIdle() {
        return this.state === STATE.IDLE;
    }

    get isInCall() {
        return this.state === STATE.IN_CALL;
    }

    get isWrapUp() {
        return this.state === STATE.WRAP_UP;
    }

    async handleCall() {
        this.isLoading = true;
        try {
            const callLog = await startCall({
                requestJson: JSON.stringify({ phoneNumber: this.phoneNumber, direction: 'Outbound' })
            });
            this.callLogId = callLog.Id;
            this.state = STATE.IN_CALL;
        } catch (error) {
            this.showToast({ title: 'Could not start the call', message: this.errorMessage(error), variant: 'error' });
        } finally {
            this.isLoading = false;
        }
    }

    async handleEndCall() {
        this.isLoading = true;
        try {
            await endCall({
                requestJson: JSON.stringify({ callLogId: this.callLogId, finalStatus: 'Completed' })
            });
            this.state = STATE.WRAP_UP;
        } catch (error) {
            this.showToast({ title: 'Could not end the call', message: this.errorMessage(error), variant: 'error' });
        } finally {
            this.isLoading = false;
        }
    }

    handleDispositionChange(event) {
        this.disposition = event.detail.value;
    }

    handleNotesChange(event) {
        this.notes = event.detail.value;
    }

    async handleSave() {
        if (!this.disposition) {
            this.showToast({ title: 'Disposition required', message: 'Please choose a disposition before saving.', variant: 'warning' });
            return;
        }
        this.isLoading = true;
        try {
            await saveDisposition({
                requestJson: JSON.stringify({
                    callLogId: this.callLogId,
                    disposition: this.disposition,
                    notes: this.notes
                })
            });
            this.showToast({ title: 'Call saved', message: 'The call log has been updated.', variant: 'success' });
            this.reset();
        } catch (error) {
            this.showToast({ title: 'Could not save the call', message: this.errorMessage(error), variant: 'error' });
        } finally {
            this.isLoading = false;
        }
    }

    reset() {
        this.state = STATE.IDLE;
        this.callLogId = null;
        this.disposition = null;
        this.notes = '';
    }

    showToast(toast) {
        this.dispatchEvent(new ShowToastEvent(toast));
    }

    errorMessage(error) {
        return error?.body?.message || 'Unexpected error';
    }

}
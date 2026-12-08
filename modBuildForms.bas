Attribute VB_Name = "modBuildForms"
Option Compare Database
Option Explicit

'=============================================================================
'  СОЗДАНИЕ ФОРМ ДЛЯ БАЗЫ ITInvent_Lite  (v4 — раннее связывание)
'
'  Запуск ОДИН раз: Alt+F11 -> Import File -> этот .bas
'                   Immediate (Ctrl+G):  BuildAllForms  + Enter
'
'  Создаёт 17 форм, привязанных к своим таблицам.
'
'  v4: вернул типы Access/DAO (Form, Control, DAO.TableDef, DAO.Field).
'      Причина прошлой ошибки 3420 — позднее связывание (As Object),
'      с ним Access не удерживает объект формы. Числа вместо констант —
'      чтобы не зависеть от подключаемых библиотек.
'=============================================================================

Private Const acForm As Integer = 2
Private Const acSaveYes As Integer = 1
Private Const acTextBox As Integer = 109
Private Const acCheckBox As Integer = 106
Private Const acLabel As Integer = 100
Private Const acDetail As Integer = 0

Private Const dbBoolean As Integer = 1
Private Const dbMemo As Integer = 12
Private Const dbAutoIncr As Integer = 16

Private curTable As String
Private curField As String

Public Sub BuildAllForms()
    On Error GoTo errh

    BuildFormFor "Активы"
    BuildFormFor "Компания"
    BuildFormFor "Расположения"
    BuildFormFor "Производители"
    BuildFormFor "Модели"
    BuildFormFor "Типы"
    BuildFormFor "Статусы"
    BuildFormFor "Сотрудники"
    BuildFormFor "Содержимое"
    BuildFormFor "ТипыДокументов"
    BuildFormFor "Документы"
    BuildFormFor "ПозицииДокумента"
    BuildFormFor "Задачи"
    BuildFormFor "Комментарии"
    BuildFormFor "Фотографии"
    BuildFormFor "Перемещения"
    BuildFormFor "Счётчики"

    MsgBox "Готово! 17 форм созданы." & vbCrLf & vbCrLf & _
           "Нажми F11 -> группа 'Формы' -> открой 'frmАктивы'.", vbInformation, "Формы созданы"
    Exit Sub
errh:
    MsgBox "Ошибка: " & Err.Number & " " & Err.Description & vbCrLf & vbCrLf & _
           "Таблица: " & curTable & vbCrLf & "Поле: " & curField, vbCritical, "BuildAllForms"
End Sub

Private Sub BuildFormFor(tblName As String)
    Dim frm As Form
    Dim tmpName As String
    Dim frmFinal As String

    curTable = tblName
    curField = ""
    frmFinal = "frm" & tblName

    ' удалить старую форму, если была
    On Error Resume Next
    DoCmd.DeleteObject acForm, frmFinal
    Err.Clear
    On Error GoTo 0

    ' создать новую форму
    Set frm = CreateForm
    tmpName = frm.Name

    frm.Caption = tblName
    frm.RecordSource = tblName
    frm.DefaultView = 0

    ' перебрать поля таблицы (раннее связывание — For Each работает)
    Dim td As DAO.TableDef
    Dim f As DAO.Field
    Dim y As Long
    y = 200

    Set td = CurrentDb.TableDefs(tblName)
    For Each f In td.Fields
        curField = f.Name
        If (f.Attributes And dbAutoIncr) <> dbAutoIncr Then
            AddFieldControl tmpName, f, y
            y = y + 480
        End If
    Next f

    ' сохранить и переименовать
    DoCmd.Close acForm, tmpName, acSaveYes
    DoCmd.Rename frmFinal, acForm, tmpName

    curField = ""
End Sub

Private Sub AddFieldControl(frmName As String, f As DAO.Field, y As Long)
    Dim ctl As Control
    Dim lbl As Control

    If f.Type = dbBoolean Then
        Set ctl = CreateControl(frmName, acCheckBox, acDetail, , , 2500, y, 2000, 250)
        ctl.ControlSource = f.Name
    ElseIf f.Type = dbMemo Then
        Set ctl = CreateControl(frmName, acTextBox, acDetail, , , 2500, y, 5200, 1100)
        ctl.ControlSource = f.Name
    Else
        Set ctl = CreateControl(frmName, acTextBox, acDetail, , , 2500, y, 4200, 280)
        ctl.ControlSource = f.Name
    End If

    Set lbl = CreateControl(frmName, acLabel, acDetail, , , 400, y, 1900, 280)
    lbl.Caption = f.Name
End Sub
